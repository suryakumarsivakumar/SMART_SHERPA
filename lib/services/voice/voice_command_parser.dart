import '../../devices/registry/device_type.dart';

enum VoiceAction {
  selectDevice,

  startProcedure,
  pauseProcedure,
  resumeProcedure,
  endProcedure,

  generatePdf,
  openHistory,

  unknown,
}

class VoiceCommand {
  final VoiceAction action;
  final DeviceType? device;

  const VoiceCommand({required this.action, this.device});
}

class VoiceCommandParser {
  VoiceCommand parse(String text) {
    final command = text.toLowerCase().trim();

    // ==========================
    // Device Selection
    // ==========================

    if (command.contains('biopsy')) {
      return const VoiceCommand(
        action: VoiceAction.selectDevice,
        device: DeviceType.biopsyGun,
      );
    }

    if (command.contains('stapler')) {
      return const VoiceCommand(
        action: VoiceAction.selectDevice,
        device: DeviceType.stapler,
      );
    }

    if (command.contains('bowel') || command.contains('grasper')) {
      return const VoiceCommand(
        action: VoiceAction.selectDevice,
        device: DeviceType.bowelGrasper,
      );
    }

    // ==========================
    // Procedure
    // ==========================

    if (command.contains('start')) {
      return const VoiceCommand(action: VoiceAction.startProcedure);
    }

    if (command.contains('end')) {
      return const VoiceCommand(action: VoiceAction.endProcedure);
    }
    // Pause
    if (text.contains("hold") ||
        text.contains("pause") ||
        text.contains("fold") ||
        text.contains("old") ||
        text.contains("pass")) {
      return const VoiceCommand(action: VoiceAction.pauseProcedure);
    }

    // Resume
    if (text.contains("continue") ||
        text.contains("resume") ||
        text.contains("continuous")) {
      return const VoiceCommand(action: VoiceAction.resumeProcedure);
    }
    // ==========================
    // Navigation
    // ==========================

    if (command.contains('history')) {
      return const VoiceCommand(action: VoiceAction.openHistory);
    }

    if (command.contains('pdf') || command.contains('report')) {
      return const VoiceCommand(action: VoiceAction.generatePdf);
    }

    return const VoiceCommand(action: VoiceAction.unknown);
  }
}
