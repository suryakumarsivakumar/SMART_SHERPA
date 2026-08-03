import 'dart:async';

import 'package:flutter/foundation.dart';

import '../speech/sherpa_speech_engine.dart';
import '../speech/speech_result.dart';

import 'voice_command.dart';
import 'voice_command_normalizer.dart';

class VoiceManager {
  //------------------------------------------------------------
  // Speech Engine
  //------------------------------------------------------------

  final SherpaSpeechEngine _speech = SherpaSpeechEngine();

  //------------------------------------------------------------
  // Subscription
  //------------------------------------------------------------

  StreamSubscription<SpeechResult>? _subscription;

  //------------------------------------------------------------
  // State
  //------------------------------------------------------------

  bool _initialized = false;

  //------------------------------------------------------------
  // Initialize
  //------------------------------------------------------------

  Future<void> initialize({
    required void Function(VoiceCommand command) onCommand,
  }) async {
    if (_initialized) {
      return;
    }

    await _speech.initialize();

    _subscription = _speech.resultStream.listen((result) {
      //--------------------------------------------------------
      // Ignore partial recognition
      //--------------------------------------------------------

      if (!result.isFinal) {
        return;
      }

      //--------------------------------------------------------
      // Debug
      //--------------------------------------------------------

      if (kDebugMode) {
        debugPrint("");
        debugPrint("========================================");
        debugPrint("VOICE MANAGER");
        debugPrint("----------------------------------------");
        debugPrint("RAW SPEECH : ${result.text}");
      }

      //--------------------------------------------------------
      // Normalize
      //--------------------------------------------------------

      final command = VoiceCommandNormalizer.instance.normalize(result.text);

      //--------------------------------------------------------
      // Ignore unknown commands
      //--------------------------------------------------------

      if (!command.isValid) {
        if (kDebugMode) {
          debugPrint("COMMAND : UNKNOWN");
          debugPrint("========================================");
        }
        return;
      }

      //--------------------------------------------------------
      // Debug
      //--------------------------------------------------------

      if (kDebugMode) {
        debugPrint("COMMAND    : ${command.type}");
        debugPrint("DEVICE     : ${command.device}");
        debugPrint("CONFIDENCE : ${command.confidence.toStringAsFixed(2)}");
        debugPrint("========================================");
      }

      //--------------------------------------------------------
      // Notify SMART
      //--------------------------------------------------------

      onCommand(command);
    });

    _initialized = true;
  }

  //------------------------------------------------------------
  // Start Listening
  //------------------------------------------------------------

  Future<void> startListening() async {
    if (!_initialized) {
      throw Exception("VoiceManager.initialize() must be called first.");
    }

    if (_speech.isRunning) {
      return;
    }

    await _speech.start();
  }

  //------------------------------------------------------------
  // Stop Listening
  //------------------------------------------------------------

  Future<void> stopListening() async {
    if (!_initialized) {
      return;
    }

    await _speech.stop();
  }

  //------------------------------------------------------------
  // Dispose
  //------------------------------------------------------------

  void dispose() {
    _subscription?.cancel();
    _speech.dispose();

    _initialized = false;
  }

  //------------------------------------------------------------
  // Status
  //------------------------------------------------------------

  bool get isInitialized => _initialized;

  bool get isListening => _speech.isRunning;
}
