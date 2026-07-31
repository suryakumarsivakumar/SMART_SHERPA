import '../../core/surgical_device.dart';
import '../../registry/device_info.dart';
import '../../registry/device_registry.dart';
import '../../registry/device_type.dart';
import '../../../graphs/models/device_graph.dart';
import '../../core/device_result.dart';
import '../../core/device_metric.dart';
import '../../../graphs/graph_type.dart';
import '../scissors_processor.dart';
import '../scissors_analytics.dart';
import '../../../graphs/models/event_force.dart';
import '../../../models/timeline_event_model.dart';
import 'package:flutter/material.dart';
import '../../../core/enums/scissors_state.dart';
import '../../../models/device_data_model.dart';
import '../../../services/sensor/sensor_processor.dart';
import '../../../services/sensor/sensor_thresholds.dart';

class ScissorsDevice implements SurgicalDevice {
  final ScissorsProcessor _processor = ScissorsProcessor();

  late final SensorProcessor _sensorProcessor = SensorProcessor(
    thresholds: sensorThresholds,
  );

  final ScissorsAnalytics deviceAnalytics = ScissorsAnalytics();

  double _currentForce = 0;

  @override
  DeviceInfo get info => DeviceRegistry.get(DeviceType.scissors);

  @override
  SensorThresholds get sensorThresholds => const SensorThresholds(
    pressThreshold: 3600,
    longPressDuration: Duration(milliseconds: 100),
  );

  @override
  String get imageAsset => "assets/device_images/biopsy_device.svg";

  @override
  String get statusCardTitle => "Scissors Status";

  @override
  double get currentForce => _currentForce;

  @override
  IconData get stateIcon {
    switch (_processor.result.state) {
      case ScissorsState.free:
        return Icons.content_cut_outlined;

      case ScissorsState.cut:
        return Icons.content_cut;
    }
  }

  @override
  Color get stateColor {
    switch (_processor.result.state) {
      case ScissorsState.free:
        return Colors.green;

      case ScissorsState.cut:
        return Colors.red;
    }
  }

  @override
  void setFree() {
    _processor.setFree();
  }

  @override
  DeviceResult get result {
    final result = _processor.result;

    return DeviceResult(
      state: result.state.name,
      primaryCount: result.cutCount,
      primaryLabel: "Cuts",
      completedEvent: false,
    );
  }

  @override
  void onSelected() {
    _processor.reset();
  }

  @override
  void onDeselected() {}

  @override
  void reset() {
    _processor.reset();
  }

  @override
  DeviceResult processSensors(DeviceDataModel data) {
    // Uses ONLY the thumb sensor (FSR1)
    _currentForce = data.fsr1Value.toDouble();

    final sensorResult = _sensorProcessor.process(data);

    final scissorsResult = _processor.processSensors(sensorResult);

    return DeviceResult(
      state: scissorsResult.state.name,
      primaryCount: scissorsResult.cutCount,
      primaryLabel: "Cuts",
      completedEvent: scissorsResult.completedEvent,
    );
  }

  @override
  Map<String, dynamic> get analytics => {
    'cutCount': _processor.result.cutCount,
    'state': _processor.result.state.name,
  };

  @override
  List<DeviceMetric> get metrics => [
    DeviceMetric(
      label: "Cut Count",
      value: _processor.result.cutCount.toString(),
    ),
    DeviceMetric(
      label: "State",
      value: _processor.result.state.name.toUpperCase(),
    ),
  ];

  @override
  String get dashboardTitle => "SCISSORS";

  @override
  String get primaryMetricLabel => "Cuts";

  @override
  List<DeviceGraph> get graphs => buildGraphs();

  @override
  List<DeviceGraph> buildGraphs() {
    return [
      DeviceGraph(type: GraphType.liveForce, title: "Live Force"),
      DeviceGraph(
        type: GraphType.forceHistory,
        title: "Cut Force History",
        data: List<EventForce>.from(deviceAnalytics.forceHistory),
      ),
      DeviceGraph(
        type: GraphType.timeline,
        title: "Cut Timeline",
        data: List<TimelineEventModel>.from(deviceAnalytics.timeline),
      ),
    ];
  }

  @override
  ScissorsAnalytics get procedureAnalytics => deviceAnalytics;
}
