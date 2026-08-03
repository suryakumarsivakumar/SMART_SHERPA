import '../../devices/registry/device_type.dart';

/// =============================================================
///
/// Canonical SMART Voice Command
///
/// This represents the FINAL interpreted command produced by the
/// voice pipeline.
///
/// Raw Speech
///      ↓
/// Phrase Matcher
///      ↓
/// Tokenizer
///      ↓
/// Matcher
///      ↓
/// VoiceCommand
///
/// =============================================================
class VoiceCommand {
  /// High-level action.
  final VoiceCommandType type;

  /// Selected surgical device (if applicable).
  final DeviceType? device;

  /// Original Sherpa output.
  final String originalText;

  /// Normalized command.
  final String normalizedText;

  /// Recognition confidence.
  final double confidence;

  const VoiceCommand({
    required this.type,
    this.device,
    required this.originalText,
    required this.normalizedText,
    required this.confidence,
  });

  bool get isValid => type != VoiceCommandType.unknown && confidence >= 0.60;

  bool get hasDevice => device != null;

  @override
  String toString() {
    return '''
VoiceCommand(
  type: $type,
  device: $device,
  confidence: ${confidence.toStringAsFixed(2)},
  original: "$originalText",
  normalized: "$normalizedText"
)
''';
  }
}

/// =============================================================
///
/// SMART Voice Actions
///
/// These describe WHAT SMART should do.
///
/// Device identity is stored separately as DeviceType.
///
/// =============================================================
enum VoiceCommandType {
  /// No valid command.
  unknown,

  /// Wake word only ("SMART")
  wake,

  /// Select a surgical instrument.
  selectDevice,

  /// Procedure controls.
  startProcedure,
  pauseProcedure,
  resumeProcedure,
  endProcedure,

  /// Future commands.
  generatePdf,
  openHistory,
}
