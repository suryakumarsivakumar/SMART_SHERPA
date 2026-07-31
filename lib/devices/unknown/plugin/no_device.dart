import '../../core/device_result.dart';
import '../../core/surgical_device.dart';
import '../../registry/device_info.dart';
import '../../registry/device_registry.dart';
import '../../registry/device_type.dart';
import '../../core/device_metric.dart';
import '../../../graphs/models/device_graph.dart';
import '../../core/empty_procedure_analytics.dart';
import 'package:flutter/material.dart';
import '../../../models/device_data_model.dart';
import '../../../services/sensor/sensor_thresholds.dart';

class NoDevice implements SurgicalDevice {
  @override
  DeviceInfo get info => DeviceRegistry.get(DeviceType.unknown);

  @override
  SensorThresholds get sensorThresholds => const SensorThresholds(
    pressThreshold: 0,
    longPressDuration: Duration.zero,
  );

  @override
  String get dashboardTitle => "NO DEVICE SELECTED";

  @override
  String get primaryMetricLabel => "";

  @override
  String get statusCardTitle => "Status";

  @override
  List<DeviceMetric> get metrics => const [];

  @override
  DeviceResult get result =>
      const DeviceResult(state: "idle", primaryCount: 0, primaryLabel: "");

  @override
  void onSelected() {}

  @override
  void onDeselected() {}

  @override
  void reset() {}

  @override
  DeviceResult processSensors(DeviceDataModel data) {
    return result;
  }

  @override
  void setFree() {}
  @override
  double get currentForce => 0;

  @override
  Map<String, dynamic> get analytics => {};

  @override
  List<DeviceGraph> get graphs => const [];

  final EmptyProcedureAnalytics _analytics = EmptyProcedureAnalytics();

  @override
  EmptyProcedureAnalytics get procedureAnalytics => _analytics;

  @override
  List<DeviceGraph> buildGraphs() => [];

  @override
  String get imageAsset => "assets/device_images/biopsy_device.svg";

  @override
  IconData get stateIcon => Icons.build;

  @override
  Color get stateColor => Colors.grey;
}
