import 'voice_dictionary.dart';

/// =============================================================
/// SMART Voice Phonetic Corrector
///
/// Sherpa
///     ↓
/// "smart by obsidiwa"
///     ↓
/// "smart biopsy"
///
/// This layer fixes ASR mistakes BEFORE tokenization.
///
/// Completely generic.
/// New instruments added to VoiceDictionary are
/// automatically included.
/// =============================================================
class VoicePhoneticCorrector {
  VoicePhoneticCorrector._();

  static final VoicePhoneticCorrector instance = VoicePhoneticCorrector._();

  //------------------------------------------------------------
  // Cache of every canonical word
  //------------------------------------------------------------

  late final List<String> _dictionary = _buildDictionary();

  //------------------------------------------------------------
  // Public
  //------------------------------------------------------------

  String correct(String sentence) {
    final words = sentence.toLowerCase().split(RegExp(r'\s+'));

    final corrected = <String>[];

    for (final word in words) {
      corrected.add(_correctWord(word));
    }

    return corrected.join(' ');
  }

  //------------------------------------------------------------
  // Correct one word
  //------------------------------------------------------------

  String _correctWord(String word) {
    if (word.isEmpty) {
      return word;
    }

    if (_dictionary.contains(word)) {
      return word;
    }

    String bestWord = word;

    double bestScore = 0;

    for (final candidate in _dictionary) {
      final score = _similarity(word, candidate);

      if (score > bestScore) {
        bestScore = score;
        bestWord = candidate;
      }
    }

    //--------------------------------------------------------
    // Confidence threshold
    //--------------------------------------------------------

    if (bestScore >= 0.72) {
      return bestWord;
    }

    return word;
  }

  //------------------------------------------------------------
  // Similarity
  //------------------------------------------------------------

  double _similarity(String a, String b) {
    final edit = _normalizedLevenshtein(a, b);

    final bigram = _bigramSimilarity(a, b);

    return (edit * 0.45) + (bigram * 0.55);
  }

  //------------------------------------------------------------
  // Levenshtein
  //------------------------------------------------------------

  double _normalizedLevenshtein(String a, String b) {
    final distance = _levenshtein(a, b);

    final maxLength = a.length > b.length ? a.length : b.length;

    if (maxLength == 0) {
      return 1.0;
    }

    return 1 - (distance / maxLength);
  }

  int _levenshtein(String s, String t) {
    final rows = s.length + 1;
    final cols = t.length + 1;

    final matrix = List.generate(rows, (_) => List.filled(cols, 0));

    for (int i = 0; i < rows; i++) {
      matrix[i][0] = i;
    }

    for (int j = 0; j < cols; j++) {
      matrix[0][j] = j;
    }

    for (int i = 1; i < rows; i++) {
      for (int j = 1; j < cols; j++) {
        final cost = s[i - 1] == t[j - 1] ? 0 : 1;

        matrix[i][j] = [
          matrix[i - 1][j] + 1,
          matrix[i][j - 1] + 1,
          matrix[i - 1][j - 1] + cost,
        ].reduce((a, b) => a < b ? a : b);
      }
    }

    return matrix[s.length][t.length];
  }

  //------------------------------------------------------------
  // Bigram similarity
  //------------------------------------------------------------

  double _bigramSimilarity(String a, String b) {
    final aSet = _bigrams(a);

    final bSet = _bigrams(b);

    if (aSet.isEmpty || bSet.isEmpty) {
      return 0;
    }

    final common = aSet.intersection(bSet).length;

    final total = aSet.union(bSet).length;

    return common / total;
  }

  Set<String> _bigrams(String word) {
    final set = <String>{};

    if (word.length < 2) {
      return set;
    }

    for (int i = 0; i < word.length - 1; i++) {
      set.add(word.substring(i, i + 2));
    }

    return set;
  }

  //------------------------------------------------------------
  // Build dictionary automatically
  //------------------------------------------------------------

  List<String> _buildDictionary() {
    final words = <String>{};

    words.addAll(VoiceDictionary.wakeWords);

    for (final aliases in VoiceDictionary.instruments.values) {
      for (final alias in aliases) {
        words.addAll(alias.split(' '));
      }
    }

    for (final aliases in VoiceDictionary.procedures.values) {
      for (final alias in aliases) {
        words.addAll(alias.split(' '));
      }
    }

    words.addAll(VoiceDictionary.wordAliases.keys);
    words.addAll(VoiceDictionary.wordAliases.values);

    return words.toList();
  }
}
