import 'dart:async';

import 'speech_service.dart';
import 'voice_command_parser.dart';

class VoiceManager {
  final SpeechService speechService;
  final VoiceCommandParser parser;

  StreamSubscription<String>? _subscription;

  VoiceManager({required this.speechService, required this.parser});

  Future<void> initialize({
    required void Function(VoiceCommand command) onCommand,
  }) async {
    final initialized = await speechService.initialize();

    if (!initialized) {
      throw Exception("Speech recognition not available");
    }

    _subscription = speechService.commandStream.listen((text) {
      final normalized = text.toLowerCase().trim();

      if (!normalized.contains("smart")) {
        print("Wake phrase missing.");
        return;
      }

      final cleaned = normalized
          .replaceFirst("smart", "")
          .replaceAll(",", "")
          .trim();

      final command = parser.parse(cleaned);

      onCommand(command);
    });
  }

  Future<void> startListening() async {
    await speechService.startListening();
  }

  Future<void> stopListening() async {
    await speechService.stopListening();
  }

  void dispose() {
    _subscription?.cancel();
    speechService.dispose();
  }
}
