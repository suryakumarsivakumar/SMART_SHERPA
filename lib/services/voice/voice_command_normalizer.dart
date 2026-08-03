import 'package:flutter/foundation.dart';
import 'voice_phonetic_corrector.dart';
import 'voice_command.dart';
import 'voice_matcher.dart';
import 'voice_phrase_matcher.dart';
import 'voice_tokenizer.dart';

/// =============================================================
///
/// SMART Voice Command Normalizer
///
/// Pipeline
///
/// Sherpa Text
///      │
///      ▼
/// Phrase Matcher
///      │
///      ▼
/// Tokenizer
///      │
///      ▼
/// Voice Matcher
///      │
///      ▼
/// VoiceCommand
///
/// =============================================================
class VoiceCommandNormalizer {
  VoiceCommandNormalizer._();

  static final VoiceCommandNormalizer instance = VoiceCommandNormalizer._();

  //------------------------------------------------------------
  // Components
  //------------------------------------------------------------
  final VoicePhoneticCorrector _phoneticCorrector =
      VoicePhoneticCorrector.instance;

  final VoicePhraseMatcher _phraseMatcher = VoicePhraseMatcher.instance;

  final VoiceTokenizer _tokenizer = VoiceTokenizer.instance;

  final VoiceMatcher _matcher = VoiceMatcher.instance;

  //------------------------------------------------------------
  // Normalize
  //------------------------------------------------------------

  VoiceCommand normalize(String rawText) {
    //----------------------------------------------------------
    // Empty input
    //----------------------------------------------------------

    if (rawText.trim().isEmpty) {
      return const VoiceCommand(
        type: VoiceCommandType.unknown,
        device: null,
        originalText: "",
        normalizedText: "",
        confidence: 0.0,
      );
    }

    //----------------------------------------------------------
    // Phonetic correction
    //----------------------------------------------------------

    final correctedSentence = _phoneticCorrector.correct(rawText);

    //----------------------------------------------------------
    // Phrase normalization
    //----------------------------------------------------------

    final normalizedSentence = _phraseMatcher.normalize(correctedSentence);
    debugPrint("");
    debugPrint("PHRASE MATCHER");
    debugPrint("INPUT  : $rawText");
    debugPrint("OUTPUT : $normalizedSentence");
    //----------------------------------------------------------
    // Tokenization
    //----------------------------------------------------------

    final tokens = _tokenizer.tokenize(normalizedSentence);
    debugPrint("");
    debugPrint("TOKENIZER");
    debugPrint("TOKENS : $tokens");

    //----------------------------------------------------------
    // Nothing meaningful after tokenization
    //----------------------------------------------------------

    if (tokens.isEmpty) {
      return VoiceCommand(
        type: VoiceCommandType.unknown,
        device: null,
        originalText: rawText,
        normalizedText: normalizedSentence,
        confidence: 0.0,
      );
    }

    //----------------------------------------------------------
    // Match command
    //----------------------------------------------------------

    final command = _matcher.match(
      originalText: rawText,
      normalizedText: normalizedSentence,
      tokens: tokens,
    );

    //----------------------------------------------------------
    // Debug Output
    //----------------------------------------------------------

    if (kDebugMode) {
      print("");
      print("========================================");
      print("VOICE NORMALIZER");
      print("----------------------------------------");
      print("RAW         : $rawText");
      print("PHONETIC    : $correctedSentence");
      print("NORMALIZED  : $normalizedSentence");
      print("TOKENS      : $tokens");
      print("TYPE        : ${command.type}");
      print("DEVICE      : ${command.device}");
      print("CONFIDENCE  : ${command.confidence.toStringAsFixed(2)}");
      print("========================================");
    }

    return command;
  }
}
