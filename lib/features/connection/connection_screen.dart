import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/dashboard_provider.dart';

class ConnectionScreen extends ConsumerWidget {
  const ConnectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            children: [
              DrawerHeader(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.health_and_safety, size: 55),
                      SizedBox(height: 10),
                      Text(
                        "SMART",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        "Surgical Monitoring & Analytics",
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),

              ListTile(
                leading: const Icon(Icons.usb),
                title: const Text("Device Connection"),
                onTap: () {
                  Navigator.pop(context);
                },
              ),

              ListTile(
                leading: const Icon(Icons.history),
                title: const Text("Procedure History"),
                onTap: () {
                  Navigator.pop(context);
                  context.go('/history');
                },
              ),

              ListTile(
                leading: const Icon(Icons.settings),
                title: const Text("Settings"),
                onTap: () {
                  Navigator.pop(context);

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Settings screen coming soon"),
                    ),
                  );
                },
              ),

              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text("About SMART"),
                onTap: () {
                  Navigator.pop(context);

                  showAboutDialog(
                    context: context,
                    applicationName: "SMART",
                    applicationVersion: "Version 1.0",
                    applicationLegalese:
                        "Surgical Monitoring and Analytics in Real Time",
                  );
                },
              ),
            ],
          ),
        ),
      ),

      appBar: AppBar(title: const Text("Device Connection")),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: const [
                    Icon(Icons.memory, size: 45, color: Colors.blue),
                    SizedBox(height: 12),
                    Text(
                      "SMART Device",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 10),
                    Divider(),
                    ListTile(
                      leading: Icon(Icons.wifi),
                      title: Text("Device Status"),
                      subtitle: Text("Ready for Connection"),
                    ),
                    ListTile(
                      leading: Icon(Icons.language),
                      title: Text("Device Address"),
                      subtitle: Text("192.168.4.1"),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Row(
                      children: [
                        Icon(Icons.menu_book, color: Colors.green),
                        SizedBox(width: 10),
                        Text(
                          "Connection Procedure",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 18),

                    Text(
                      "1. Power ON the SMART device.",
                      style: TextStyle(fontSize: 16),
                    ),

                    SizedBox(height: 8),

                    Text(
                      "2. Enable Wi-Fi on your mobile or tablet.",
                      style: TextStyle(fontSize: 16),
                    ),

                    SizedBox(height: 8),

                    Text(
                      "3. Connect to the SMART Wi-Fi network.",
                      style: TextStyle(fontSize: 16),
                    ),

                    SizedBox(height: 8),

                    Text(
                      "4. Return to the SMART application.",
                      style: TextStyle(fontSize: 16),
                    ),

                    SizedBox(height: 8),

                    Text(
                      "5. Press the Connect button on the Home screen.",
                      style: TextStyle(fontSize: 16),
                    ),

                    SizedBox(height: 8),

                    Text(
                      "6. Wait until 'SMART Device Connected' is displayed.",
                      style: TextStyle(fontSize: 16),
                    ),

                    SizedBox(height: 8),

                    Text(
                      "7. Select or create a patient and begin the procedure.",
                      style: TextStyle(fontSize: 16),
                    ),

                    SizedBox(height: 18),

                    Divider(),

                    SizedBox(height: 10),

                    Row(
                      children: [
                        Icon(Icons.info, color: Colors.blue),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            "Bluetooth is NOT required. Only connect to the SMART Wi-Fi network.",
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            Card(
              elevation: 3,
              child: Padding(
                padding: EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Row(
                      children: [
                        Icon(Icons.lightbulb_outline, color: Colors.orange),
                        SizedBox(width: 10),
                        Text(
                          "Tips & Troubleshooting",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 16),

                    Text(
                      "• Ensure the SMART device is powered ON.",
                      style: TextStyle(fontSize: 16),
                    ),

                    SizedBox(height: 8),

                    Text(
                      "• Make sure your device is connected to the SMART Wi-Fi network.",
                      style: TextStyle(fontSize: 16),
                    ),

                    SizedBox(height: 8),

                    Text(
                      "• Stay within Wi-Fi range during the procedure.",
                      style: TextStyle(fontSize: 16),
                    ),

                    SizedBox(height: 8),

                    Text(
                      "• If the connection fails, reconnect to SMART Wi-Fi and try again.",
                      style: TextStyle(fontSize: 16),
                    ),

                    SizedBox(height: 8),

                    Text(
                      "• Previous patient reports can be accessed anytime from the Procedure History menu.",
                      style: TextStyle(fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.wifi),
                label: const Text(
                  "Connect to SMART Device",
                  style: TextStyle(fontSize: 18),
                ),
                onPressed: () async {
                  final dashboardNotifier = ref.read(
                    dashboardProvider.notifier,
                  );

                  final connected = await dashboardNotifier
                      .checkConnectionOnly();

                  if (connected) {
                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("SMART Device Connected"),
                        backgroundColor: Colors.green,
                      ),
                    );

                    context.go('/patient');
                  } else {
                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          "Unable to connect.\n"
                          "Please verify that:\n"
                          "• SMART device is powered ON\n"
                          "• Wi-Fi is connected to SMART\n"
                          "• Device is within range",
                        ),
                        backgroundColor: Colors.red,
                        duration: Duration(seconds: 4),
                      ),
                    );
                  }
                },
              ),
            ),

            const SizedBox(height: 30),

            Center(
              child: Text(
                "SMART v1.0\nSurgical Monitoring & Analytics in Real Time",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
