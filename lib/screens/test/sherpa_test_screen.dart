import 'dart:async';

import '../../services/voice/voice_command_normalizer.dart';
import '../../services/voice/voice_phrase_matcher.dart';
import '../../services/voice/voice_tokenizer.dart';

import 'package:flutter/material.dart';

import '../../services/speech/sherpa_speech_engine.dart';
import '../../services/speech/speech_result.dart';

class SherpaTestScreen extends StatefulWidget {
  const SherpaTestScreen({super.key});

  @override
  State<SherpaTestScreen> createState() => _SherpaTestScreenState();
}

class _SherpaTestScreenState extends State<SherpaTestScreen> {
  final SherpaSpeechEngine _engine = SherpaSpeechEngine();

  StreamSubscription<SpeechResult>? _subscription;

  String _rawSpeech = "";

  String _normalized = "";

  String _tokens = "";

  String _command = "";

  String _device = "";

  String _confidence = "";

  bool _running = false;

  @override
  void initState() {
    super.initState();
  }

  Future<void> _startRecognition() async {
    if (_running) return;

    await _engine.initialize();

    _subscription = _engine.resultStream.listen((result) {
      final raw = result.text;

      final normalized = VoicePhraseMatcher.instance.normalize(raw);

      final tokens = VoiceTokenizer.instance.tokenize(normalized);

      final command = VoiceCommandNormalizer.instance.normalize(raw);

      setState(() {
        _rawSpeech = raw;

        _normalized = normalized;

        _tokens = tokens.join(", ");

        _command = command.type.name;

        _device = command.device?.name ?? "-";

        _confidence = command.confidence.toStringAsFixed(2);
      });
    });
    await _engine.start();

    _running = true;
  }

  Future<void> _stopRecognition() async {
    if (!_running) return;

    await _engine.stop();

    await _subscription?.cancel();

    _running = false;
  }

  @override
  void dispose() {
    _subscription?.cancel();

    _engine.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Sherpa Test")),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 30),

            const Text(
              "Recognized Text",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 25),

            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "RAW SPEECH",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),

                    Text(_rawSpeech),

                    Divider(),

                    Text(
                      "NORMALIZED",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),

                    Text(_normalized),

                    Divider(),

                    Text(
                      "TOKENS",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),

                    Text(_tokens),

                    Divider(),

                    Text(
                      "COMMAND",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),

                    Text(_command),

                    Divider(),

                    Text(
                      "DEVICE",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),

                    Text(_device),

                    Divider(),

                    Text(
                      "CONFIDENCE",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),

                    Text(_confidence),
                  ],
                ),
              ),
            ),

            const Spacer(),

            ElevatedButton(
              onPressed: _running ? _stopRecognition : _startRecognition,
              child: Text(_running ? "Stop Recognition" : "Start Recognition"),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
