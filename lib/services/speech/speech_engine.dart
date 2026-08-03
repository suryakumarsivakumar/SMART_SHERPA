import 'speech_result.dart';

abstract class SpeechEngine {
  Future<void> initialize();

  Future<void> start();

  Future<void> stop();

  Stream<SpeechResult> get resultStream;
}
