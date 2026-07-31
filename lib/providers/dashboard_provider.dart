import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../models/device_data_model.dart';
import '../models/session_model.dart';
import '../models/force_data_model.dart';
import '../models/timeline_event_model.dart';
import '../models/graph_point.dart';
import '../repositories/session_repository.dart';
import '../repositories/analytics_repository.dart';
import '../devices/core/device_metric.dart';
import '../services/wifi/esp32_service.dart';
import '../devices/manager/device_manager.dart';
import '../devices/registry/device_type.dart';
import 'dashboard_state.dart';
import 'service_provider.dart';
import 'session_provider.dart';
import '../devices/core/surgical_device.dart';
import 'package:flutter/material.dart';
import '../services/voice/speech_service.dart';
import '../services/voice/voice_command_parser.dart';
import '../services/voice/voice_manager.dart';

final dashboardProvider =
    StateNotifierProvider<DashboardNotifier, DashboardState>((ref) {
      return DashboardNotifier(ref.read(esp32ServiceProvider), ref);
    });

class DashboardNotifier extends StateNotifier<DashboardState> {
  DashboardNotifier(this._service, this.ref) : super(DashboardState.initial()) {
    _deviceManager = DeviceManager();
    _initializeVoice();
  }

  final DateFormat _dateTimeFormat = DateFormat('dd-MM-yyyy HH:mm:ss');
  final Esp32Service _service;
  final Ref ref;

  final SessionRepository _sessionRepository = SessionRepository();
  final AnalyticsRepository _analyticsRepository = AnalyticsRepository();

  final Box<TimelineEventModel> timelineBox = Hive.box<TimelineEventModel>(
    'timeline_events',
  );

  final List<GraphPoint> _graphPoints = [];

  double _graphX = 0;

  late final DeviceManager _deviceManager;
  DeviceManager get deviceManager => _deviceManager;
  SurgicalDevice get currentPlugin => _deviceManager.currentPlugin;

  String get primaryMetricLabel => _deviceManager.primaryMetricLabel;

  String get dashboardTitle => _deviceManager.dashboardTitle;

  String get statusCardTitle => _deviceManager.currentPlugin.statusCardTitle;

  Color get stateColor => _deviceManager.currentPlugin.stateColor;

  List<DeviceMetric> get metrics => _deviceManager.currentPlugin.metrics;

  Timer? _firedTimer;

  SessionModel? currentSession;

  StreamSubscription? _subscription;
  bool _isPaused = false;

  int _pressCount = 0;

  double _forceSum = 0;

  double _maxForce = 0;

  int _forceSamples = 0;

  DateTime? _startTime;

  final SpeechService _speechService = SpeechService();

  String _deviceTypeToName(DeviceType type) {
    switch (type) {
      case DeviceType.biopsyGun:
        return "Biopsy Device";
      case DeviceType.bowelGrasper:
        return "Bowel Grasper";
      case DeviceType.dissector:
        return "Dissector";
      case DeviceType.trocar:
        return "Trocar";
      case DeviceType.tacker:
        return "Tacker";
      case DeviceType.forceps:
        return "Forceps";
      case DeviceType.needleHolder:
        return "Needle Holder";
      case DeviceType.suction:
        return "Suction";
      case DeviceType.scissors:
        return "Scissors";
      case DeviceType.clipApplier:
        return "Clip Applier";
      default:
        return "Unknown";
    }
  }

  late final VoiceManager _voiceManager = VoiceManager(
    speechService: _speechService,
    parser: VoiceCommandParser(),
  );
  // ===================================================
  // CONNECTION TEST ONLY
  // ===================================================
  Future<void> _initializeVoice() async {
    try {
      await _voiceManager.initialize(onCommand: _handleVoiceCommand);

      debugPrint("Voice Manager Initialized");

      await _voiceManager.startListening();

      debugPrint("Voice Listening Started");
    } catch (e) {
      debugPrint("Voice Initialization Failed: $e");
    }
  }

  Future<bool> checkConnectionOnly() async {
    return await _service.testConnection();
  }

  void selectDevice(DeviceType type) {
    final deviceName = _deviceTypeToName(type);

    final session = ref.read(sessionProvider);

    if (!session.selectedDevices.contains(deviceName)) {
      debugPrint("Device not selected for today's surgery.");

      return;
    }

    ref.read(sessionProvider.notifier).selectCurrentDevice(deviceName);

    _deviceManager.selectDevice(type);

    _updateSelectedDeviceState();
  }

  void _handleVoiceCommand(VoiceCommand command) {
    switch (command.action) {
      case VoiceAction.selectDevice:
        if (command.device != null) {
          debugPrint("VOICE → Select Device: ${command.device}");

          selectDevice(command.device!);
        }
        break;

      case VoiceAction.startProcedure:
        debugPrint("VOICE → Start Procedure");

        final session = ref.read(sessionProvider);

        if (session.startTime != null) {
          debugPrint("Procedure already started.");

          break;
        }

        startMonitoring();
        break;

      case VoiceAction.pauseProcedure:
        debugPrint("VOICE → Pause Procedure");

        pauseMonitoring();

        break;

      case VoiceAction.resumeProcedure:
        debugPrint("VOICE → Resume Procedure");

        resumeMonitoring();

        break;

      case VoiceAction.endProcedure:
        debugPrint("VOICE → End Procedure");

        stopMonitoring();
        break;

      case VoiceAction.generatePdf:
        debugPrint("VOICE → Generate PDF");

        break;

      case VoiceAction.openHistory:
        debugPrint("VOICE → Open History");

        break;

      case VoiceAction.unknown:
        debugPrint("VOICE → Unknown Command");

        break;
    }
  }

  void _updateSelectedDeviceState() {
    state = state.copyWith(
      selectedDevice: _deviceManager.currentDevice,
      selectedDeviceName: _deviceManager.currentInfo.displayName,
      primaryMetricLabel: _deviceManager.primaryMetricLabel,
      metrics: List.from(_deviceManager.currentPlugin.metrics),
      graphs: _deviceManager.currentPlugin.buildGraphs(),
    );
  }
  // ===================================================
  // START MONITORING
  // ===================================================

  Future<bool> startMonitoring() async {
    final connected = await _service.testConnection();

    if (!connected) {
      return false;
    }

    // RESET EVERYTHING FOR NEW PROCEDURE

    _pressCount = 0;
    _maxForce = 0;
    _forceSum = 0;
    _forceSamples = 0;

    if (_deviceManager.currentDevice != DeviceType.unknown) {
      _deviceManager.currentPlugin.reset();
    }

    final analytics = _deviceManager.currentPlugin.procedureAnalytics;

    analytics.clear();

    _graphPoints.clear();

    _graphX = 0;

    _firedTimer?.cancel();

    state = state.copyWith(
      selectedDevice: _deviceManager.currentDevice,
      selectedDeviceName: _deviceManager.currentInfo.displayName,
      primaryMetricLabel: _deviceManager.primaryMetricLabel,
      metrics: List.from(_deviceManager.currentPlugin.metrics),
      graphs: _deviceManager.currentPlugin.buildGraphs(),
    );
    _startTime = DateTime.now();
    ref.read(sessionProvider.notifier).startProcedure();

    final session = ref.read(sessionProvider);

    currentSession = SessionModel(
      sessionId: const Uuid().v4(),

      patientId: session.patient?.patientId ?? 'UNKNOWN_PATIENT',

      doctorId: session.doctor?.doctorId ?? 'UNKNOWN_DOCTOR',

      deviceId: session.currentDevice ?? 'NO_DEVICE',

      patientName: session.patient?.patientName ?? 'Unknown Patient',

      doctorName: session.doctor?.doctorName ?? 'Unknown Doctor',

      deviceName: session.currentDevice ?? 'No Device Selected',

      uhid: session.patient?.uhid ?? '',

      ipNumber: session.patient?.ipNumber ?? '',

      admissionNumber: session.patient?.admissionNumber ?? '',

      ward: session.patient?.ward ?? '',

      bedNumber: session.patient?.bedNumber ?? '',

      bedType: session.patient?.bedType ?? '',

      procedureName: session.patient?.procedureName ?? '',

      dob: session.patient?.dob ?? DateTime.now(),

      age: session.patient?.age ?? 0,

      gender: session.patient?.gender ?? '',

      mobileNumber: session.patient?.mobileNumber ?? '',

      hospitalName: session.patient?.hospitalName ?? '',

      department: session.patient?.department ?? '',

      diagnosis: session.patient?.diagnosis ?? '',

      notes: session.patient?.notes ?? '',

      doctorHospital: session.doctor?.hospital ?? '',

      specialization: session.doctor?.specialization ?? '',

      contactNumber: session.doctor?.contactNumber ?? '',

      anesthetistName: session.doctor?.anesthetistName ?? '',

      otInchargeName: session.doctor?.otInchargeName ?? '',

      surgeryType: session.doctor?.surgeryType ?? '',

      totalPressCount: 0,
      totalSamples: 0,
      averageForce: 0,
      maxForce: 0,
      durationSeconds: 0,
      startTime: DateTime.now(),
      endTime: DateTime.now(),
      timelineEvents: [],
    );

    _service.startMonitoring();

    _subscription = _service.dataStream.listen(_processData);

    state = state.copyWith(procedureStarted: true);

    return true;
  }

  void pauseMonitoring() {
    if (_isPaused) {
      debugPrint("Already paused.");
      return;
    }

    _isPaused = true;

    state = state.copyWith(isPaused: true, currentState: "PAUSED");

    debugPrint("Procedure Paused");
  }

  void resumeMonitoring() {
    if (!_isPaused) {
      debugPrint("Already running.");
      return;
    }

    _isPaused = false;

    state = state.copyWith(
      isPaused: false,
      currentState: currentPlugin.result.state.toUpperCase(),
    );

    debugPrint("Procedure Resumed");
  }

  void _processData(DeviceDataModel data) {
    state = state.copyWith(latestData: data);
    if (_deviceManager.currentDevice == DeviceType.unknown) {
      return;
    }
    if (_isPaused) {
      return;
    }
    final result = _deviceManager.currentPlugin.processSensors(data);

    if (result.completedEvent) {
      _pressCount++;

      currentPlugin.procedureAnalytics.recordEvent(
        eventNumber: result.primaryCount,
        peakForce: currentPlugin.currentForce,
        timestamp: DateTime.now(),
      );
    }

    _forceSamples++;

    final liveForce = currentPlugin.currentForce;

    _forceSum += liveForce;

    _graphX++;

    _graphPoints.add(GraphPoint(x: _graphX, y: liveForce));

    if (_graphPoints.length > 100) {
      _graphPoints.removeAt(0);
    }

    if (liveForce > _maxForce) {
      _maxForce = liveForce;
    }

    _analyticsRepository.saveForce(
      ForceDataModel(force: liveForce, timestamp: DateTime.now()),
    );

    final average = _forceSamples == 0 ? 0.0 : _forceSum / _forceSamples;

    final duration = DateTime.now().difference(_startTime!);

    state = state.copyWith(
      currentState: _deviceManager.currentPlugin.result.state.toUpperCase(),
      graphPoints: List.from(_graphPoints),
      metrics: List.from(_deviceManager.currentPlugin.metrics),
      graphs: _deviceManager.currentPlugin.buildGraphs(),
      primaryMetricCount: _deviceManager.currentPlugin.result.primaryCount,
      latestData: data,
      totalPressCount: _pressCount,
      averageForce: average,
      maxForce: _maxForce,
      usageDuration: duration,
    );
  }

  Future<void> stopMonitoring() async {
    _service.stopMonitoring();

    await _subscription?.cancel();
    ref.read(sessionProvider.notifier).endProcedure();

    if (currentSession != null) {
      final sessionData = ref.read(sessionProvider);

      currentSession!
        ..totalPressCount = _pressCount
        ..totalSamples = state.primaryMetricCount
        ..averageForce = (_forceSamples == 0) ? 0 : _forceSum / _forceSamples
        ..maxForce = _maxForce
        ..durationSeconds = DateTime.now().difference(_startTime!).inSeconds
        ..endTime = DateTime.now()
        ..timelineEvents = sessionData.timeline
            .map(
              (e) =>
                  '${e.device}|${_dateTimeFormat.format(e.timestamp)}|${e.event}',
            )
            .toList();

      await _sessionRepository.save(currentSession!);
    } else {}

    state = state.copyWith(procedureEnded: true);

    ref.read(sessionProvider.notifier).selectCurrentDevice("");
  }
}
