import '../../core/surgical_device.dart';
import '../../registry/device_info.dart';
import '../../registry/device_registry.dart';
import '../../registry/device_type.dart';
import '../../core/device_result.dart';
import '../../core/device_metric.dart';
import '../../../graphs/models/device_graph.dart';
import '../../core/empty_procedure_analytics.dart';
import 'package:flutter/material.dart';
import '../../../models/device_data_model.dart';

class BowelGrasperDevice implements SurgicalDevice {
  double _currentForce = 0;

  @override
  double get currentForce => _currentForce;
  @override
  DeviceInfo get info => DeviceRegistry.get(DeviceType.bowelGrasper);
  @override
  String get dashboardTitle => "BOWEL GRASPER";

  @override
  String get primaryMetricLabel => "Grasps";

  @override
  String get statusCardTitle => "Grasper State";
  @override
  void onSelected() {}

  @override
  void onDeselected() {}

  @override
  void reset() {}

  @override
  Map<String, dynamic> get analytics => {'grasps': 0, 'duration': 0};

  // Temporary implementations
  @override
  DeviceResult processSensors(DeviceDataModel data) {
    _currentForce = data.fsr1Value > data.fsr2Value
        ? data.fsr1Value.toDouble()
        : data.fsr2Value.toDouble();

    return result;
  }

  @override
  DeviceResult get result => const DeviceResult(
    state: 'free',
    primaryCount: 0,
    primaryLabel: 'Grasps',
  );

  @override
  void setFree() {}

  @override
  List<DeviceMetric> get metrics => [
    const DeviceMetric(label: "Grasps", value: "0"),
  ];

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
  Color get stateColor => Colors.green;
}
