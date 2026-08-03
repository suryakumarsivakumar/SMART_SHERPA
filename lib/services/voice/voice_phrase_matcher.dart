import 'voice_dictionary.dart';

/// ============================================================
/// SMART Voice Phrase Matcher
///
/// Runs BEFORE tokenization.
///
/// Example:
///
/// buy up see device
///
/// ↓
///
/// biopsy device
///
/// ============================================================

class VoicePhraseMatcher {
  VoicePhraseMatcher._();

  static final instance = VoicePhraseMatcher._();

  //------------------------------------------------------------
  // Public
  //------------------------------------------------------------

  String normalize(String sentence) {
    sentence = sentence.toLowerCase();

    sentence = sentence.replaceAll(RegExp(r'[^a-z0-9 ]'), ' ');

    sentence = sentence.replaceAll(RegExp(r'\s+'), ' ').trim();

    return _replacePhrases(sentence);
  }

  //------------------------------------------------------------
  // Replace every phrase
  //------------------------------------------------------------

  String _replacePhrases(String sentence) {
    final phrases = VoiceDictionary.phraseAliases.keys.toList()
      ..sort((a, b) => b.length.compareTo(a.length));

    for (final phrase in phrases) {
      final replacement = VoiceDictionary.phraseAliases[phrase]!;

      sentence = sentence.replaceAll(phrase, replacement);
    }

    return sentence;
  }
}
