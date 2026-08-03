import 'voice_command.dart';
import 'voice_dictionary.dart';

/// =============================================================
/// SMART Voice Matcher
///
/// Matches normalized tokens against the SMART dictionary.
///
/// This version is completely generic.
///
/// To support a new instrument,
/// ONLY edit VoiceDictionary.
///
/// No changes are required here.
/// =============================================================
class VoiceMatcher {
  VoiceMatcher._();

  static final VoiceMatcher instance = VoiceMatcher._();

  //------------------------------------------------------------
  // Public
  //------------------------------------------------------------

  VoiceCommand match({
    required String originalText,
    required String normalizedText,
    required List<String> tokens,
  }) {
    VoiceCommand best = _unknown(originalText, normalizedText);

    //----------------------------------------------------------
    // Device Matching
    //----------------------------------------------------------

    final device = _matchDevice(originalText, normalizedText, tokens);

    if (device.confidence > best.confidence) {
      best = device;
    }

    //----------------------------------------------------------
    // Procedure Matching
    //----------------------------------------------------------

    final procedure = _matchProcedure(originalText, normalizedText, tokens);

    if (procedure.confidence > best.confidence) {
      best = procedure;
    }
    print("");
    print("VOICE MATCHER");
    print("TYPE       : ${best.type}");
    print("DEVICE     : ${best.device}");
    print("CONFIDENCE : ${best.confidence}");
    print("");
    return best;
  }

  //------------------------------------------------------------
  // Device Matching
  //------------------------------------------------------------

  VoiceCommand _matchDevice(
    String originalText,
    String normalizedText,
    List<String> tokens,
  ) {
    VoiceCommand best = _unknown(originalText, normalizedText);

    VoiceDictionary.instruments.forEach((device, aliases) {
      final confidence = _scoreAliases(aliases, tokens);

      if (confidence > best.confidence) {
        best = VoiceCommand(
          type: VoiceCommandType.selectDevice,
          device: device,
          originalText: originalText,
          normalizedText: normalizedText,
          confidence: confidence,
        );
      }
    });

    return best;
  }

  //------------------------------------------------------------
  // Procedure Matching
  //------------------------------------------------------------

  VoiceCommand _matchProcedure(
    String originalText,
    String normalizedText,
    List<String> tokens,
  ) {
    VoiceCommand best = _unknown(originalText, normalizedText);

    VoiceDictionary.procedures.forEach((type, aliases) {
      final confidence = _scoreAliases(aliases, tokens);

      if (confidence > best.confidence) {
        best = VoiceCommand(
          type: type,
          device: null,
          originalText: originalText,
          normalizedText: normalizedText,
          confidence: confidence,
        );
      }
    });

    return best;
  }

  //------------------------------------------------------------
  // Score aliases
  //------------------------------------------------------------

  double _scoreAliases(List<String> aliases, List<String> tokens) {
    double best = 0;

    for (final alias in aliases) {
      final score = _scoreAlias(alias, tokens);

      if (score > best) {
        best = score;
      }
    }

    return best;
  }

  //------------------------------------------------------------
  // Score one alias
  //------------------------------------------------------------

  double _scoreAlias(String alias, List<String> tokens) {
    final expectedWords = alias.split(' ');

    double matchedWeight = 0;

    double totalWeight = 0;

    for (final word in expectedWords) {
      final weight = VoiceDictionary.wordWeights[word] ?? 1.0;

      totalWeight += weight;

      if (tokens.contains(word)) {
        matchedWeight += weight;
      }
    }

    if (totalWeight == 0) {
      return 0;
    }

    return matchedWeight / totalWeight;
  }
  //------------------------------------------------------------
  // Unknown Command
  //------------------------------------------------------------

  VoiceCommand _unknown(String originalText, String normalizedText) {
    return VoiceCommand(
      type: VoiceCommandType.unknown,
      device: null,
      originalText: originalText,
      normalizedText: normalizedText,
      confidence: 0.0,
    );
  }
}
