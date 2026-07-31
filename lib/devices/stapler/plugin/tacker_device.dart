import '../../core/surgical_device.dart';
import '../../registry/device_info.dart';
import '../../registry/device_registry.dart';
import '../../registry/device_type.dart';
import '../../../graphs/models/device_graph.dart';
import '../../core/device_result.dart';
import '../../core/device_metric.dart';
import '../../../graphs/graph_type.dart';
import '../tacker_processor.dart';
import '../tacker_analytics.dart';
import '../../../graphs/models/event_force.dart';
import '../../../models/timeline_event_model.dart';
import 'package:flutter/material.dart';
import '../../../core/enums/tacker_state.dart';
import '../../../models/device_data_model.dart';
import '../../../services/sensor/sensor_processor.dart';
import '../../../services/sensor/sensor_thresholds.dart';

class TackerDevice implements SurgicalDevice {
  final TackerProcessor _processor = TackerProcessor();
  late final SensorProcessor _sensorProcessor = SensorProcessor(
    thresholds: sensorThresholds,
  );
  final TackerAnalytics deviceAnalytics = TackerAnalytics();
  double _currentForce = 0;

  @override
  DeviceInfo get info => DeviceRegistry.get(DeviceType.tacker);
  @override
  SensorThresholds get sensorThresholds => const SensorThresholds(
    pressThreshold: 3600,
    longPressDuration: Duration(milliseconds: 100),
  );
  @override
  String get imageAsset => "assets/device_images/biopsy_device.svg";

  @override
  String get statusCardTitle => "Tacker Status";

  @override
  double get currentForce => _currentForce;
  @override
  IconData get stateIcon {
    switch (_processor.result.state) {
      case TackerState.idle:
        return Icons.lock_open;

      case TackerState.fired:
        return Icons.flash_on;
    }
  }

  @override
  Color get stateColor {
    switch (_processor.result.state) {
      case TackerState.idle:
        return Colors.green;

      case TackerState.fired:
        return Colors.red;
    }
  }

  @override
  void setFree() {
    _processor.setIdle();
  }

  @override
  DeviceResult get result {
    final result = _processor.result;

    return DeviceResult(
      state: result.state.name,
      primaryCount: result.fireCount,
      primaryLabel: 'Firings',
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
    // Live force for graphs/dashboard
    _currentForce = data.fsr2Value.toDouble();

    // Let the processor manage the state machine
    final sensorResult = _sensorProcessor.process(data);

    final staplerResult = _processor.processSensors(sensorResult);

    return DeviceResult(
      state: staplerResult.state.name,
      primaryCount: staplerResult.fireCount,
      primaryLabel: "Fires",
      completedEvent: staplerResult.completedEvent,
    );
  }

  @override
  Map<String, dynamic> get analytics => {
    'fireCount': _processor.result.fireCount,
    'state': _processor.result.state.name,
  };

  @override
  List<DeviceMetric> get metrics => [
    DeviceMetric(
      label: 'Fire Count',
      value: _processor.result.fireCount.toString(),
    ),
    DeviceMetric(
      label: 'State',
      value: _processor.result.state.name.toUpperCase(),
    ),
  ];

  @override
  String get dashboardTitle => 'SURGICAL STAPLER';

  @override
  String get primaryMetricLabel => 'Firings';

  @override
  List<DeviceGraph> get graphs => buildGraphs();
  @override
  List<DeviceGraph> buildGraphs() {
    return [
      DeviceGraph(type: GraphType.liveForce, title: "Live Force"),

      DeviceGraph(
        type: GraphType.forceHistory,
        title: "Fire Force History",
        data: List<EventForce>.from(deviceAnalytics.forceHistory),
      ),

      DeviceGraph(
        type: GraphType.timeline,
        title: "Fire Timeline",
        data: List<TimelineEventModel>.from(deviceAnalytics.timeline),
      ),
    ];
  }

  @override
  TackerAnalytics get procedureAnalytics => deviceAnalytics;
}
