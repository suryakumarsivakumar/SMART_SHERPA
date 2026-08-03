import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../devices/registry/device_type.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/pdf_provider.dart';
import '../../providers/session_provider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../graphs/renderer/graph_renderer.dart';
import '../../graphs/graph_type.dart';
import '../../graphs/renderer/live_graph_renderer.dart';
import '../../providers/dashboard_state.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});
  Future<void> _handleBack(
    BuildContext context,
    WidgetRef ref,
    DashboardState dashboard,
  ) async {
    // Procedure already ended -> just go to history
    if (dashboard.procedureEnded) {
      context.go('/history');
      return;
    }

    final leave = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text("End Procedure?"),
          content: const Text(
            "Monitoring is currently active.\n\n"
            "Ending the procedure will:\n"
            "• Stop monitoring\n"
            "• Save the procedure\n"
            "• Open Procedure History\n\n"
            "Do you want to continue?",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Continue Procedure"),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text("End & Exit"),
            ),
          ],
        );
      },
    );

    if (leave != true) return;

    if (!context.mounted) return;

    await _endProcedure(context, ref.read(dashboardProvider.notifier));
  }

  Future<void> _endProcedure(
    BuildContext context,
    DashboardNotifier dashboardNotifier,
  ) async {
    await dashboardNotifier.stopMonitoring();

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Procedure completed successfully")),
    );

    context.go('/history');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(dashboardProvider);
    final session = ref.watch(sessionProvider);
    final procedureStarted = session.startTime != null;
    final pdfService = ref.read(pdfProvider);
    final dashboardNotifier = ref.read(dashboardProvider.notifier);
    final data = dashboard.latestData;
    final stateColor = dashboardNotifier.stateColor;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        await _handleBack(context, ref, dashboard);
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () async {
              _handleBack(context, ref, dashboard);
            },
          ),
          title: Text(
            dashboard.selectedDevice == DeviceType.unknown
                ? "SMART Dashboard"
                : "${dashboard.selectedDeviceName} Dashboard",
          ),
        ),

        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),

          child: Column(
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Icon(
                        dashboard.procedureEnded
                            ? Icons.check_circle
                            : procedureStarted
                            ? Icons.play_circle_fill
                            : Icons.mic,
                        size: 60,
                        color: dashboard.procedureEnded
                            ? Colors.redAccent
                            : procedureStarted
                            ? Colors.greenAccent
                            : Colors.orangeAccent,
                      ),

                      const SizedBox(height: 12),

                      Text(
                        dashboard.procedureEnded
                            ? "Procedure Ended"
                            : procedureStarted
                            ? "Procedure Running"
                            : "Procedure Monitoring Not Started",
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        dashboard.procedureEnded
                            ? "Monitoring has stopped. You can now generate the PDF report or view the procedure history."
                            : procedureStarted
                            ? "Monitoring is active."
                            : "Say 'SMART start procedure' to begin monitoring.",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ),
              //--------------------------------
              // DEVICE STATE
              //--------------------------------
              if (dashboard.selectedDevice == DeviceType.unknown)
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Icon(Icons.mic, size: 60, color: Colors.orangeAccent),
                        SizedBox(height: 12),
                        Text(
                          "No Device Selected",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          procedureStarted
                              ? "Use a SMART voice command to select the instrument you want to monitor."
                              : "Start the procedure first, then use a SMART voice command to select the instrument.",
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),

                  child: Column(
                    children: [
                      Text(
                        dashboardNotifier.statusCardTitle.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 20),

                      Icon(
                        dashboardNotifier.currentPlugin.stateIcon,
                        size: 80,
                        color: stateColor,
                      ),

                      const SizedBox(height: 15),

                      Text(
                        dashboard.currentState.toUpperCase(),
                        style: TextStyle(
                          fontSize: 42,
                          fontWeight: FontWeight.bold,
                          color: stateColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              //--------------------------------
              // SAMPLES + BATTERY
              //--------------------------------
              Row(
                children: [
                  Expanded(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),

                        child: Column(
                          children: [
                            SizedBox(
                              width: 40,
                              height: 40,
                              child: SvgPicture.asset(
                                dashboardNotifier.currentPlugin.imageAsset,
                                width: 40,
                                height: 40,
                                fit: BoxFit.contain,
                              ),
                            ),
                            const SizedBox(height: 10),

                            Text(
                              dashboard.primaryMetricLabel,
                              style: const TextStyle(fontSize: 18),
                            ),

                            Text(
                              dashboard.primaryMetricCount.toString(),
                              style: const TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  Expanded(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),

                        child: Column(
                          children: [
                            const Icon(Icons.battery_full, size: 40),

                            const SizedBox(height: 10),

                            const Text(
                              "Battery",
                              style: TextStyle(fontSize: 18),
                            ),

                            Text(
                              "${data?.batteryPercent ?? 0}%",
                              style: const TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              //--------------------------------
              // LIVE FORCE GRAPH
              //--------------------------------
              LiveGraphRenderer(points: dashboard.graphPoints),

              const SizedBox(height: 20),

              const SizedBox(height: 20),
              ...dashboard.graphs
                  .where((graph) => graph.type != GraphType.liveForce)
                  .map((graph) => GraphRenderer(graph: graph)),
              //--------------------------------
              // CURRENT FORCE
              //--------------------------------
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),

                  child: Column(
                    children: [
                      const Text(
                        "Current Force",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 20),

                      Text(
                        dashboardNotifier.currentPlugin.currentForce
                            .toStringAsFixed(0),
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.teal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              //--------------------------------
              // ANALYTICS
              //--------------------------------
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),

                  child: Column(
                    children: [
                      const Text(
                        "Usage Analytics",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 20),

                      ...dashboard.metrics.map(
                        (metric) => ListTile(
                          leading: const Icon(Icons.analytics),
                          title: Text(metric.label),
                          trailing: Text(metric.value),
                        ),
                      ),

                      ListTile(
                        leading: const Icon(Icons.bar_chart),
                        title: const Text("Average Force"),
                        trailing: Text(
                          dashboard.averageForce.toStringAsFixed(1),
                        ),
                      ),

                      ListTile(
                        leading: const Icon(Icons.trending_up),
                        title: const Text("Maximum Force"),
                        trailing: Text(dashboard.maxForce.toStringAsFixed(1)),
                      ),

                      ListTile(
                        leading: const Icon(Icons.timer),
                        title: const Text("Duration"),
                        trailing: Text("${dashboard.usageDuration.inSeconds}s"),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              //--------------------------------
              // PATIENT / DOCTOR / DEVICE
              //--------------------------------
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.person),
                      title: const Text("Patient"),
                      subtitle: Text(
                        session.patient?.patientName ?? "No Patient",
                      ),
                    ),

                    ListTile(
                      leading: const Icon(Icons.local_hospital),
                      title: const Text("Doctor"),
                      subtitle: Text(session.doctor?.doctorName ?? "No Doctor"),
                    ),

                    ListTile(
                      leading: SizedBox(
                        width: 36,
                        height: 36,
                        child: SvgPicture.asset(
                          dashboardNotifier.currentPlugin.imageAsset,
                          fit: BoxFit.contain,
                        ),
                      ),
                      title: const Text("Selected Device"),
                      subtitle: Text(
                        dashboard.selectedDeviceName,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              //--------------------------------
              // GENERATE PDF
              //--------------------------------
              SizedBox(
                width: double.infinity,

                child: ElevatedButton.icon(
                  onPressed: dashboard.procedureEnded
                      ? () async {
                          final file = await pdfService.generateReport(
                            session: session,
                            totalPresses: dashboard.totalPressCount,
                            totalSamples: dashboard.primaryMetricCount,
                            averageForce: dashboard.averageForce,
                            maximumForce: dashboard.maxForce,
                            duration: dashboard.usageDuration,
                          );

                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("Saved: ${file.path}")),
                            );
                          }
                        }
                      : null,

                  icon: const Icon(Icons.picture_as_pdf),

                  label: const Text("Generate PDF"),
                ),
              ),

              const SizedBox(height: 10),

              //--------------------------------
              // HISTORY
              //--------------------------------
              SizedBox(
                width: double.infinity,

                child: OutlinedButton.icon(
                  onPressed: dashboard.procedureEnded
                      ? () {
                          context.go('/history');
                        }
                      : null,
                  icon: const Icon(Icons.history),

                  label: const Text('Procedure History'),
                ),
              ),

              const SizedBox(height: 20),

              //--------------------------------
              // END PROCEDURE
              //--------------------------------
              SizedBox(
                width: double.infinity,

                child: dashboard.procedureEnded
                    ? FilledButton.icon(
                        onPressed: null,

                        icon: const Icon(Icons.check_circle),

                        label: const Text('Procedure Ended'),
                      )
                    : ElevatedButton.icon(
                        onPressed: () async {
                          await _endProcedure(context, dashboardNotifier);
                        },
                        icon: const Icon(Icons.stop),
                        label: const Text('End Procedure'),
                      ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
