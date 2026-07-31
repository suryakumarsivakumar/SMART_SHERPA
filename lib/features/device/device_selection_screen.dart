import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../devices/registry/device_type.dart';
import '../../providers/session_provider.dart';
import '../../providers/dashboard_provider.dart';
import 'package:flutter_svg/flutter_svg.dart';

class DeviceSelectionScreen extends ConsumerStatefulWidget {
  const DeviceSelectionScreen({super.key});

  @override
  ConsumerState<DeviceSelectionScreen> createState() =>
      _DeviceSelectionScreenState();
}

class _DeviceSelectionScreenState extends ConsumerState<DeviceSelectionScreen> {
  final Set<String> selectedDevices = {};
  final Map<String, DeviceType> deviceMap = {
    "Biopsy Device": DeviceType.biopsyGun,
    "Bowel Grasper": DeviceType.bowelGrasper,
    "Dissector": DeviceType.dissector,
    "Trocar": DeviceType.trocar,
    "Tacker": DeviceType.tacker,
    "Forceps": DeviceType.forceps,
    "Needle Holder": DeviceType.needleHolder,
    "Suction": DeviceType.suction,
    "Scissors": DeviceType.scissors,
    "Clip Applier": DeviceType.clipApplier,
  };

  @override
  void initState() {
    super.initState();

    ref.listenManual(dashboardProvider, (previous, next) {
      if (next.procedureStarted) {
        context.go('/dashboard');
      }
    });
  }

  Widget buildDeviceCard(String title, String imagePath) {
    final selected = selectedDevices.contains(title);

    return GestureDetector(
      onTap: () {
        setState(() {
          if (selectedDevices.contains(title)) {
            selectedDevices.remove(title);
          } else {
            selectedDevices.add(title);
          }
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: selected ? Colors.teal.withValues(alpha: 0.2) : Colors.white10,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? Colors.teal : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 52,
              height: 52,
              child: SvgPicture.asset(imagePath, fit: BoxFit.contain),
            ),

            const SizedBox(width: 20),

            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            if (selected) const Icon(Icons.check_circle, color: Colors.green),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            context.go('/doctor');
          },
        ),
        title: const Text("Select Device"),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              buildDeviceCard(
                "Biopsy Device",
                "assets/device_images/biopsy_device.svg",
              ),

              buildDeviceCard(
                "Bowel Grasper",
                "assets/device_images/biopsy_device.svg",
              ),

              buildDeviceCard(
                "Dissector",
                "assets/device_images/biopsy_device.svg",
              ),

              buildDeviceCard(
                "Trocar",
                "assets/device_images/biopsy_device.svg",
              ),

              buildDeviceCard(
                "Tacker",
                "assets/device_images/surgical_stapler.svg",
              ),

              buildDeviceCard(
                "Forceps",
                "assets/device_images/biopsy_device.svg",
              ),

              buildDeviceCard(
                "Needle Holder",
                "assets/device_images/biopsy_device.svg",
              ),

              buildDeviceCard(
                "Suction",
                "assets/device_images/biopsy_device.svg",
              ),

              buildDeviceCard(
                "Scissors",
                "assets/device_images/biopsy_device.svg",
              ),

              buildDeviceCard(
                "Clip Applier",
                "assets/device_images/biopsy_device.svg",
              ),
              const SizedBox(height: 40),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (selectedDevices.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Select at least one device"),
                        ),
                      );
                      return;
                    }

                    ref
                        .read(sessionProvider.notifier)
                        .saveSelectedDevices(selectedDevices.toList());

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          "Procedure setup saved.\nSay 'SMART start procedure' to begin.",
                        ),
                      ),
                    );
                  },
                  child: const Text("Save Procedure Setup"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
