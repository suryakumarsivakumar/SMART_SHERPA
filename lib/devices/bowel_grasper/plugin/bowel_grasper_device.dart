import '../../core/surgical_device.dart';
import '../../registry/device_info.dart';
import '../../registry/device_registry.dart';
import '../../registry/device_type.dart';
import '../../../graphs/models/device_graph.dart';
import '../../core/device_result.dart';
import '../../core/device_metric.dart';
import '../../../graphs/graph_type.dart';
import '../bowel_grasper_processor.dart';
import '../bowel_grasper_analytics.dart';
import '../../../graphs/models/event_force.dart';
import '../../../models/timeline_event_model.dart';
import 'package:flutter/material.dart';
import '../../../core/enums/bowel_grasper_state.dart';
import '../../../models/device_data_model.dart';
import '../../../services/sensor/sensor_processor.dart';
import '../../../services/sensor/sensor_thresholds.dart';

class BowelGrasperDevice implements SurgicalDevice {
  final BowelGrasperProcessor _processor = BowelGrasperProcessor();

  late final SensorProcessor _sensorProcessor = SensorProcessor(
    thresholds: sensorThresholds,
  );

  final BowelGrasperAnalytics deviceAnalytics = BowelGrasperAnalytics();

  double _currentForce = 0;

  @override
  DeviceInfo get info => DeviceRegistry.get(DeviceType.bowelGrasper);

  @override
  SensorThresholds get sensorThresholds => const SensorThresholds(
    pressThreshold: 3600,
    longPressDuration: Duration(milliseconds: 100),
  );

  @override
  String get imageAsset => "assets/device_images/biopsy_device.svg";

  @override
  String get statusCardTitle => "Bowel Grasper Status";

  @override
  double get currentForce => _currentForce;

  @override
  IconData get stateIcon {
    switch (_processor.result.state) {
      case BowelGrasperState.release:
        return Icons.pan_tool_outlined;

      case BowelGrasperState.hold:
        return Icons.pan_tool;
    }
  }

  @override
  Color get stateColor {
    switch (_processor.result.state) {
      case BowelGrasperState.release:
        return Colors.green;

      case BowelGrasperState.hold:
        return Colors.orange;
    }
  }

  @override
  void setFree() {
    _processor.setRelease();
  }

  @override
  DeviceResult get result {
    final result = _processor.result;

    return DeviceResult(
      state: result.state.name,
      primaryCount: result.holdCount,
      primaryLabel: "Holds",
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

    final bowelResult = _processor.processSensors(sensorResult);

    return DeviceResult(
      state: bowelResult.state.name,
      primaryCount: bowelResult.holdCount,
      primaryLabel: "Holds",
      completedEvent: bowelResult.completedEvent,
    );
  }

  @override
  Map<String, dynamic> get analytics => {
    'holdCount': _processor.result.holdCount,
    'state': _processor.result.state.name,
  };

  @override
  List<DeviceMetric> get metrics => [
    DeviceMetric(
      label: "Hold Count",
      value: _processor.result.holdCount.toString(),
    ),
    DeviceMetric(
      label: "State",
      value: _processor.result.state.name.toUpperCase(),
    ),
  ];

  @override
  String get dashboardTitle => "BOWEL GRASPER";

  @override
  String get primaryMetricLabel => "Holds";

  @override
  List<DeviceGraph> get graphs => buildGraphs();

  @override
  List<DeviceGraph> buildGraphs() {
    return [
      DeviceGraph(type: GraphType.liveForce, title: "Live Force"),
      DeviceGraph(
        type: GraphType.forceHistory,
        title: "Hold Force History",
        data: List<EventForce>.from(deviceAnalytics.forceHistory),
      ),
      DeviceGraph(
        type: GraphType.timeline,
        title: "Hold Timeline",
        data: List<TimelineEventModel>.from(deviceAnalytics.timeline),
      ),
    ];
  }

  @override
  BowelGrasperAnalytics get procedureAnalytics => deviceAnalytics;
}
