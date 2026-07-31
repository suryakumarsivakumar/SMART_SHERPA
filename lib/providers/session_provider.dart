import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/timeline_event_model.dart';
import '../models/patient_model.dart';
import '../models/doctor_model.dart';

class SessionData {
  final PatientModel? patient;
  final DoctorModel? doctor;
  final List<String> selectedDevices;
  final String? currentDevice;

  final DateTime? startTime;
  final DateTime? endTime;

  final List<TimelineEventModel> timeline;

  SessionData({
    this.patient,
    this.doctor,
    this.selectedDevices = const [],
    this.currentDevice,
    this.startTime,
    this.endTime,
    this.timeline = const [],
  });

  SessionData copyWith({
    PatientModel? patient,
    DoctorModel? doctor,
    List<String>? selectedDevices,
    String? currentDevice,
    DateTime? startTime,
    DateTime? endTime,
    List<TimelineEventModel>? timeline,
  }) {
    return SessionData(
      patient: patient ?? this.patient,
      doctor: doctor ?? this.doctor,
      selectedDevices: selectedDevices ?? this.selectedDevices,
      currentDevice: currentDevice ?? this.currentDevice,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      timeline: timeline ?? this.timeline,
    );
  }
}

class SessionNotifier extends StateNotifier<SessionData> {
  SessionNotifier() : super(SessionData());

  void savePatient(PatientModel patient) {
    state = state.copyWith(patient: patient);
  }

  void saveDoctor(DoctorModel doctor) {
    state = state.copyWith(doctor: doctor);
  }

  void saveSelectedDevices(List<String> devices) {
    state = state.copyWith(selectedDevices: devices);
  }

  void selectCurrentDevice(String device) {
    state = state.copyWith(currentDevice: device);
  }

  void resetSession() {
    state = SessionData();
  }
  // ==========================================
  // PROCEDURE START
  // ==========================================

  void startProcedure() {
    state = state.copyWith(
      startTime: DateTime.now(),
      timeline: [
        ...state.timeline,
        TimelineEventModel(
          device: state.currentDevice ?? "No Device Selected",
          timestamp: DateTime.now(),
          event: "Procedure Started",
        ),
      ],
    );
  }

  // ==========================================
  // SAMPLE COLLECTED
  // ==========================================

  void recordEvent({required String device, required String event}) {
    state = state.copyWith(
      timeline: [
        ...state.timeline,
        TimelineEventModel(
          device: device,
          event: event,
          timestamp: DateTime.now(),
        ),
      ],
    );
  }

  // ==========================================
  // PROCEDURE END
  // ==========================================

  void endProcedure() {
    state = state.copyWith(
      endTime: DateTime.now(),
      timeline: [
        ...state.timeline,
        TimelineEventModel(
          device: state.currentDevice ?? "No Device Selected",
          timestamp: DateTime.now(),
          event: "Procedure Completed",
        ),
      ],
    );
  }
}

final sessionProvider = StateNotifierProvider<SessionNotifier, SessionData>(
  (ref) => SessionNotifier(),
);
