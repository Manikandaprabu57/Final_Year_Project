import 'package:flutter/services.dart';

class SpellCorrector {
  static Set<String> dictionary = {};
  static Map<String, int> frequency = {};

  /// Load dictionary only once
  static Future<void> load() async {
    final data = await rootBundle.loadString('assets/dictionary/words.txt');

    final words = data.split('\n');

    for (var w in words) {
      w = w.trim().toLowerCase();
      if (w.isEmpty) continue;

      dictionary.add(w);
      frequency[w] = (frequency[w] ?? 0) + 1;
    }
  }

  /// Correct full paragraph
  static String correctText(String text) {
    // Use splitMapJoin to find words and correct them, 
    // while preserving all non-word characters (spaces, punctuation)
    return text.splitMapJoin(
      RegExp(r'[a-zA-Z]+'),
      onMatch: (m) => _correctWord(m.group(0)!),
      onNonMatch: (n) => n,
    );
  }

  /// Correct single word
  static String _correctWord(String word) {
    final lower = word.toLowerCase();

    if (dictionary.contains(lower)) return word;

    String best = word;
    int bestScore = 999;
    
    // Strict max distance: don't correct if word is too far (avoids garbage -> random word)
    // e.g. "brooketic" (dist 8) should NOT become "broken"
    const int maxDist = 2;

    for (var dictWord in dictionary) {
      
      // Optimization: skip if length difference is too big
      if ((dictWord.length - lower.length).abs() > maxDist) continue;

      int dist = _distance(lower, dictWord);

      if (dist <= maxDist) {
        if (dist < bestScore || (dist == bestScore && _freq(dictWord) > _freq(best))) {
          bestScore = dist;
          best = dictWord;
        }
      }
    }

    // If no good match found within threshold, return original
    if (bestScore > maxDist) return word;

    // preserve capital letter
    if (word.isNotEmpty && word[0] == word[0].toUpperCase()) {
      return best[0].toUpperCase() + best.substring(1);
    }

    return best;
  }

  static int _freq(String w) => frequency[w] ?? 0;

  /// Levenshtein Distance
  static int _distance(String a, String b) {
    List<List<int>> dp =
        List.generate(a.length + 1, (_) => List.filled(b.length + 1, 0));

    for (int i = 0; i <= a.length; i++) {
      dp[i][0] = i;
    }
    for (int j = 0; j <= b.length; j++) {
      dp[0][j] = j;
    }

    for (int i = 1; i <= a.length; i++) {
      for (int j = 1; j <= b.length; j++) {
        int cost = a[i - 1] == b[j - 1] ? 0 : 1;

        dp[i][j] = [
          dp[i - 1][j] + 1,
          dp[i][j - 1] + 1,
          dp[i - 1][j - 1] + cost
        ].reduce((a, b) => a < b ? a : b);
      }
    }

    return dp[a.length][b.length];
  }
}
