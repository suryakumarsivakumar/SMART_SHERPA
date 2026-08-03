abstract class AudioSource {
  Future<void> start();

  Future<void> stop();

  Stream<List<int>> get pcmStream;
}
