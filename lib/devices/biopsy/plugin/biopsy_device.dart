import '../../core/surgical_device.dart';
import '../../registry/device_info.dart';
import '../../registry/device_registry.dart';
import '../../registry/device_type.dart';
import '../biopsy_processor.dart';
import '../../core/device_result.dart';
import '../../core/device_metric.dart';
import '../../../graphs/models/device_graph.dart';
import '../../../graphs/graph_type.dart';
import '../biopsy_analytics.dart';
import '../../../graphs/models/event_force.dart';
import '../../../models/timeline_event_model.dart';
import '../../../core/enums/biopsy_state.dart';
import 'package:flutter/material.dart';
import '../../../models/device_data_model.dart';
import '../../../services/sensor/sensor_thresholds.dart';
import '../../../services/sensor/sensor_processor.dart';

class BiopsyDevice implements SurgicalDevice {
  final BiopsyProcessor _processor = BiopsyProcessor();
  late final SensorProcessor _sensorProcessor = SensorProcessor(
    thresholds: sensorThresholds,
  );
  final BiopsyAnalytics deviceAnalytics = BiopsyAnalytics();
  double _currentForce = 0;
  @override
  DeviceInfo get info => DeviceRegistry.get(DeviceType.biopsyGun);

  @override
  SensorThresholds get sensorThresholds => const SensorThresholds(
    pressThreshold: 3600,
    longPressDuration: Duration(milliseconds: 100),
  );
  @override
  String get dashboardTitle => "BIOPSY DEVICE";

  @override
  String get primaryMetricLabel => "Samples";
  @override
  String get statusCardTitle => "Biopsy Status";
  @override
  double get currentForce => _currentForce;
  @override
  String get imageAsset => "assets/device_images/biopsy_device.svg";

  @override
  IconData get stateIcon {
    switch (_processor.result.state) {
      case BiopsyState.free:
        return Icons.lock_open;

      case BiopsyState.armed:
        return Icons.security;

      case BiopsyState.fired:
        return Icons.flash_on;
    }
  }

  @override
  Color get stateColor {
    switch (_processor.result.state) {
      case BiopsyState.free:
        return Colors.green;

      case BiopsyState.armed:
        return Colors.orange;

      case BiopsyState.fired:
        return Colors.red;
    }
  }

  @override
  DeviceResult processSensors(DeviceDataModel data) {
    // Live force for dashboard
    _currentForce = data.fsr1Value.toDouble();

    // Convert raw sensor values into events
    final sensorResult = _sensorProcessor.process(data);

    // Run the biopsy state machine
    final biopsyResult = _processor.processSensors(sensorResult);

    return DeviceResult(
      state: biopsyResult.state.name,
      primaryCount: biopsyResult.sampleCount,
      primaryLabel: "Samples",
      completedEvent: biopsyResult.completedEvent,
    );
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
      primaryCount: result.sampleCount,
      primaryLabel: "Samples",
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
  Map<String, dynamic> get analytics => {
    'sampleCount': _processor.result.sampleCount,
    'state': _processor.result.state.name,
  };

  @override
  List<DeviceMetric> get metrics => [
    DeviceMetric(label: 'Samples', value: result.primaryCount.toString()),
    DeviceMetric(label: 'State', value: result.state.toUpperCase()),
  ];
  @override
  List<DeviceGraph> get graphs => buildGraphs();
  @override
  List<DeviceGraph> buildGraphs() {
    return [
      DeviceGraph(type: GraphType.liveForce, title: "Live Force"),

      DeviceGraph(
        type: GraphType.forceHistory,
        title: "Biopsy Force History",
        data: List<EventForce>.from(deviceAnalytics.forceHistory),
      ),

      DeviceGraph(
        type: GraphType.timeline,
        title: "Procedure Timeline",
        data: List<TimelineEventModel>.from(deviceAnalytics.timeline),
      ),
    ];
  }

  @override
  BiopsyAnalytics get procedureAnalytics => deviceAnalytics;
}
