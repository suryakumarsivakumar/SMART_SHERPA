import 'dart:typed_data';

import 'package:sherpa_onnx/sherpa_onnx.dart';

import 'sherpa_utils.dart';

class SherpaVadService {
  late final VoiceActivityDetector _vad;

  bool _initialized = false;

  bool get initialized => _initialized;

  Future<void> initialize() async {
    if (_initialized) return;

    final model = await copyAssetFile("assets/models/silero/silero_vad.onnx");

    final config = VadModelConfig(
      sileroVad: SileroVadModelConfig(
        model: model,

        // Less aggressive detection
        threshold: 0.35,

        // Wait longer before deciding speech ended
        minSilenceDuration: 0.80,

        // Ignore tiny noises
        minSpeechDuration: 0.30,

        windowSize: 512,

        // Long enough for complete commands
        maxSpeechDuration: 8.0,
      ),
      sampleRate: 16000,
      numThreads: 2,
      provider: "cpu",
      debug: true,
    );

    _vad = VoiceActivityDetector(config: config, bufferSizeInSeconds: 5);

    _initialized = true;
  }

  //-----------------------------------------------------------------
  // Feed audio into VAD
  //-----------------------------------------------------------------

  void acceptWaveform(Float32List samples) {
    _vad.acceptWaveform(samples);

    if (_vad.isDetected()) {
      print("🎤 Speech detected");
    }

    if (!_vad.isEmpty()) {
      print("✅ Complete speech segment ready");
    }
  }

  //-----------------------------------------------------------------
  // Is speech currently being detected?
  //-----------------------------------------------------------------

  bool get isSpeechDetected => _vad.isDetected();

  //-----------------------------------------------------------------
  // Has VAD produced a complete speech segment?
  //-----------------------------------------------------------------

  bool get hasSpeechSegment => !_vad.isEmpty();

  //-----------------------------------------------------------------
  // Get next speech segment
  //-----------------------------------------------------------------

  SpeechSegment popSegment() {
    final segment = _vad.front();

    print(
      "Segment Length: ${(segment.samples.length / 16000).toStringAsFixed(2)} sec",
    );

    _vad.pop();

    return segment;
  }

  //-----------------------------------------------------------------
  // Flush remaining buffered speech
  //-----------------------------------------------------------------

  void flush() {
    _vad.flush();
  }

  //-----------------------------------------------------------------
  // Reset detector
  //-----------------------------------------------------------------

  void reset() {
    _vad.reset();
  }

  //-----------------------------------------------------------------
  // Dispose
  //-----------------------------------------------------------------

  void dispose() {
    _vad.free();
  }
}
