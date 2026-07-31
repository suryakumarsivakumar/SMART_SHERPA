import '../models/device_data_model.dart';
import '../models/graph_point.dart';
import '../devices/registry/device_type.dart';
import '../graphs/models/device_graph.dart';
import '../devices/core/device_metric.dart';

class DashboardState {
  final DeviceDataModel? latestData;

  final int totalPressCount;

  final double averageForce;

  final double maxForce;

  final List<GraphPoint> graphPoints;
  final List<DeviceGraph> graphs;

  final Duration usageDuration;
  final String currentState;

  final int primaryMetricCount;
  final bool procedureEnded;
  final bool procedureStarted;
  final DeviceType selectedDevice;
  final List<DeviceMetric> metrics;

  final String selectedDeviceName;
  final String primaryMetricLabel;
  final bool isPaused;
  const DashboardState({
    required this.procedureEnded,
    required this.procedureStarted,
    required this.graphPoints,
    required this.graphs,
    required this.latestData,
    required this.totalPressCount,
    required this.averageForce,
    required this.maxForce,
    required this.usageDuration,
    required this.currentState,
    required this.primaryMetricCount,
    required this.selectedDevice,
    required this.selectedDeviceName,
    required this.metrics,
    required this.isPaused,

    this.primaryMetricLabel = '',
  });

  factory DashboardState.initial() {
    return const DashboardState(
      procedureEnded: false,
      procedureStarted: false,
      isPaused: false,
      graphPoints: [],
      graphs: [],
      metrics: [],
      currentState: 'IDLE',
      primaryMetricCount: 0,
      latestData: null,
      totalPressCount: 0,
      averageForce: 0,
      maxForce: 0,
      usageDuration: Duration.zero,
      selectedDevice: DeviceType.unknown,
      selectedDeviceName: 'No Device Selected',
      primaryMetricLabel: 'Count',
    );
  }

  DashboardState copyWith({
    bool? procedureEnded,
    bool? procedureStarted,
    List<GraphPoint>? graphPoints,
    List<DeviceGraph>? graphs,
    String? currentState,
    int? primaryMetricCount,
    DeviceDataModel? latestData,
    int? totalPressCount,
    double? averageForce,
    double? maxForce,
    Duration? usageDuration,
    DeviceType? selectedDevice,
    String? selectedDeviceName,
    String? primaryMetricLabel,
    List<DeviceMetric>? metrics,
    bool? isPaused,
  }) {
    return DashboardState(
      procedureEnded: procedureEnded ?? this.procedureEnded,
      procedureStarted: procedureStarted ?? this.procedureStarted,
      graphPoints: graphPoints ?? this.graphPoints,
      graphs: graphs ?? this.graphs,
      metrics: metrics ?? this.metrics,
      currentState: currentState ?? this.currentState,
      primaryMetricCount: primaryMetricCount ?? this.primaryMetricCount,
      latestData: latestData ?? this.latestData,
      totalPressCount: totalPressCount ?? this.totalPressCount,
      averageForce: averageForce ?? this.averageForce,
      maxForce: maxForce ?? this.maxForce,
      usageDuration: usageDuration ?? this.usageDuration,
      selectedDevice: selectedDevice ?? this.selectedDevice,
      selectedDeviceName: selectedDeviceName ?? this.selectedDeviceName,
      primaryMetricLabel: primaryMetricLabel ?? this.primaryMetricLabel,
      isPaused: isPaused ?? this.isPaused,
    );
  }
}
