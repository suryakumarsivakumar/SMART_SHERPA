import 'voice_dictionary.dart';

/// =============================================================
/// SMART Voice Tokenizer
///
/// Converts raw Sherpa output into clean normalized tokens.
///
/// Example:
///
/// " SMART... Bio See Device!! "
///
/// ↓
///
/// ["smart","biopsy","device"]
///
/// =============================================================
class VoiceTokenizer {
  VoiceTokenizer._();

  static final VoiceTokenizer instance = VoiceTokenizer._();

  //------------------------------------------------------------
  // Words that carry no meaning
  //------------------------------------------------------------

  static const Set<String> stopWords = {
    "the",
    "a",
    "an",
    "is",
    "are",
    "of",
    "to",
    "for",
    "please",
    "hey",
    "okay",
    "ok",
    "uh",
    "um",
    "hmm",
    "device",
  };

  //------------------------------------------------------------
  // Main Tokenizer
  //------------------------------------------------------------

  List<String> tokenize(String input) {
    //----------------------------------------------------------
    // Lowercase
    //----------------------------------------------------------

    input = input.toLowerCase();

    //----------------------------------------------------------
    // Remove punctuation
    //----------------------------------------------------------

    input = input.replaceAll(RegExp(r'[^a-z0-9 ]'), ' ');

    //----------------------------------------------------------
    // Collapse multiple spaces
    //----------------------------------------------------------

    input = input.replaceAll(RegExp(r'\s+'), ' ').trim();

    //----------------------------------------------------------
    // Split
    //----------------------------------------------------------

    List<String> words = input.split(' ');

    //----------------------------------------------------------
    // Remove stop words
    //----------------------------------------------------------

    words = words.where((w) => !stopWords.contains(w)).toList();

    //----------------------------------------------------------
    // Normalize each word
    //----------------------------------------------------------

    words = words.map(_normalizeWord).toList();

    //----------------------------------------------------------
    // Remove duplicates
    //----------------------------------------------------------

    final seen = <String>{};

    words = words.where((w) {
      if (seen.contains(w)) {
        return false;
      }

      seen.add(w);

      return true;
    }).toList();

    return words;
  }

  //------------------------------------------------------------
  // Normalize one word
  //------------------------------------------------------------

  String _normalizeWord(String word) {
    return VoiceDictionary.wordAliases[word] ?? word;
  }

  //------------------------------------------------------------
  // Utility
  //------------------------------------------------------------

  String normalizeSentence(String sentence) {
    return tokenize(sentence).join(' ');
  }
}
