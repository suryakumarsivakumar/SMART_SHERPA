import 'dart:async';
import 'dart:typed_data';

import '../wifi/audio_service.dart';

class PcmAudioSource {
  final AudioService _audioService = AudioService();

  final StreamController<Float32List> _controller =
      StreamController.broadcast();

  Stream<Float32List> get stream => _controller.stream;

  bool _running = false;

  Future<void> start() async {
    if (_running) return;

    _running = true;

    while (_running) {
      final Int16List? pcm = await _audioService.getPCM();

      if (pcm == null) continue;

      final Float32List samples = Float32List(pcm.length);

      for (int i = 0; i < pcm.length; i++) {
        samples[i] = pcm[i] / 32768.0;
      }

      _controller.add(samples);
    }
  }

  void stop() {
    _running = false;
  }

  void dispose() {
    stop();
    _controller.close();
  }
}
