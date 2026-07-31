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

// ==========================
// Device Aliases
// ==========================

const List<String> biopsyAliases = [
  'biopsy',
  'biopsy gun',
  'gun',
  'smart biopsy',
];

const List<String> tackerAliases = [
  'tacker',
  'tracker',
  'taker',
  'stacker',
  'takkar',
  'takar',
  'tacar',
  'taaker',
  'taakar',
  'smart tacker',
  'smart tracker',
  'smart taker',
  'smart stacker',
];

const List<String> bowelAliases = [
  'bowel',
  'grasper',
  'bowel grasper',
  'bowel grasp',
  'grasp',
  'grassper',
  'graspar',
  'grasper device',
  'smart bowel',
];

const List<String> scissorsAliases = [
  'scissors',
  'scissor',
  'sciser',
  'sizer',
  'smart scissors',
  'scissor device',
];

// ==========================
// Helper
// ==========================

bool containsAny(String text, List<String> aliases) {
  return aliases.any((alias) => text.contains(alias));
}

class VoiceCommandParser {
  VoiceCommand parse(String text) {
    final command = text.toLowerCase().trim();

    // ==========================
    // Device Selection
    // ==========================

    if (containsAny(command, biopsyAliases)) {
      return const VoiceCommand(
        action: VoiceAction.selectDevice,
        device: DeviceType.biopsyGun,
      );
    }

    if (containsAny(command, tackerAliases)) {
      return const VoiceCommand(
        action: VoiceAction.selectDevice,
        device: DeviceType.tacker,
      );
    }

    if (containsAny(command, bowelAliases)) {
      return const VoiceCommand(
        action: VoiceAction.selectDevice,
        device: DeviceType.bowelGrasper,
      );
    }

    if (containsAny(command, scissorsAliases)) {
      return const VoiceCommand(
        action: VoiceAction.selectDevice,
        device: DeviceType.scissors,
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

    if (containsAny(command, ['hold', 'pause', 'fold', 'old', 'pass'])) {
      return const VoiceCommand(action: VoiceAction.pauseProcedure);
    }

    // Resume

    if (containsAny(command, ['continue', 'resume', 'continuous'])) {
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
