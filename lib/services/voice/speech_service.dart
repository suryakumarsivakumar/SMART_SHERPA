import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart';

class SpeechService {
  final SpeechToText _speech = SpeechToText();

  final StreamController<String> _controller =
      StreamController<String>.broadcast();

  Stream<String> get commandStream => _controller.stream;

  bool _initialized = false;
  bool _listening = false;
  bool _shouldKeepListening = false;

  bool get isListening => _listening;

  Future<bool> initialize() async {
    if (_initialized) return true;

    _initialized = await _speech.initialize(
      onStatus: _onStatus,
      onError: _onError,
    );

    return _initialized;
  }

  Future<void> startListening() async {
    if (!_initialized) return;
    if (_shouldKeepListening) return;

    _shouldKeepListening = true;

    await _startSession();
  }

  Future<void> _startSession() async {
    if (!_shouldKeepListening) return;

    _listening = true;

    await _speech.listen(
      partialResults: false,
      onResult: (result) {
        if (result.finalResult) {
          final text = result.recognizedWords.trim();

          if (text.isNotEmpty) {
            debugPrint("VOICE: $text");
            _controller.add(text);
          }
        }
      },
    );
  }

  Future<void> stopListening() async {
    _shouldKeepListening = false;
    _listening = false;

    await _speech.stop();
  }

  void _onStatus(String status) {
    debugPrint("Speech Status: $status");

    if (!_shouldKeepListening) return;

    if (status == "done" || status == "notListening" || status == "inactive") {
      Future.delayed(const Duration(milliseconds: 300), () async {
        if (_shouldKeepListening) {
          await _startSession();
        }
      });
    }
  }

  void _onError(dynamic error) {
    debugPrint("Speech Error: $error");

    if (!_shouldKeepListening) return;

    Future.delayed(const Duration(milliseconds: 500), () async {
      if (_shouldKeepListening) {
        await _startSession();
      }
    });
  }

  void dispose() {
    _shouldKeepListening = false;
    _speech.stop();
    _controller.close();
  }
}
