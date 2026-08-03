class SpeechResult {
  final String text;

  final double confidence;

  final bool isFinal;

  const SpeechResult({
    required this.text,
    required this.confidence,
    required this.isFinal,
  });

  bool get isEmpty => text.trim().isEmpty;

  @override
  String toString() {
    return 'SpeechResult(text: $text, confidence: $confidence, final: $isFinal)';
  }
}
