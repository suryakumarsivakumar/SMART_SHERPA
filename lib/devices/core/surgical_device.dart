import 'device_result.dart';
import '../registry/device_info.dart';
import 'device_metric.dart';
import '../../graphs/models/device_graph.dart';
import 'procedure_analytics.dart';
import 'package:flutter/material.dart';
import '../../../models/device_data_model.dart';
import '../../services/sensor/sensor_thresholds.dart';

abstract class SurgicalDevice {
  DeviceInfo get info;
  SensorThresholds get sensorThresholds;
  String get dashboardTitle;

  String get primaryMetricLabel;
  String get statusCardTitle;
  String get imageAsset;
  IconData get stateIcon;
  DeviceResult get result;
  Color get stateColor;
  double get currentForce;
  void onSelected();

  void onDeselected();

  void reset();

  DeviceResult processSensors(DeviceDataModel data);

  void setFree();

  Map<String, dynamic> get analytics;

  List<DeviceMetric> get metrics;

  List<DeviceGraph> get graphs;

  List<DeviceGraph> buildGraphs();

  ProcedureAnalytics get procedureAnalytics;
}
