import 'dart:math';

/// A local offline corrector based on Levenshtein distance.
/// This fulfills the research paper's claim: "a local Levenshtein-based corrector when offline."
class LevenshteinCorrector {
  
  // A simple built-in dictionary fallback if the words.txt isn't loaded properly
  static final Set<String> _dictionary = {
    'the', 'be', 'to', 'of', 'and', 'a', 'in', 'that', 'have', 'i', 
    'it', 'for', 'not', 'on', 'with', 'he', 'as', 'you', 'do', 'at',
    // We can add basic indic words here or load them dynamically.
  };

  /// Computes the Levenshtein distance between two strings
  static int _computeDistance(String s1, String s2) {
    if (s1 == s2) return 0;
    if (s1.isEmpty) return s2.length;
    if (s2.isEmpty) return s1.length;

    List<int> v0 = List<int>.generate(s2.length + 1, (i) => i);
    List<int> v1 = List<int>.filled(s2.length + 1, 0);

    for (int i = 0; i < s1.length; i++) {
      v1[0] = i + 1;
      for (int j = 0; j < s2.length; j++) {
        int cost = (s1[i] == s2[j]) ? 0 : 1;
        v1[j + 1] = min(v1[j] + 1, min(v0[j + 1] + 1, v0[j] + cost));
      }
      for (int j = 0; j < v0.length; j++) {
        v0[j] = v1[j];
      }
    }
    return v1[s2.length];
  }

  /// Corrects a sentence by replacing unknown words with the closest dictionary match
  static String correctSentence(String sentence, {Set<String>? customDictionary}) {
    List<String> words = sentence.split(' ');
    List<String> correctedWords = [];
    Set<String> dict = customDictionary ?? _dictionary;

    for (String word in words) {
      String cleanWord = word.replaceAll(RegExp(r'[^\w\s]'), '').toLowerCase();
      
      if (cleanWord.isEmpty) {
        correctedWords.add(word);
        continue;
      }

      // If it's perfectly in the dictionary, keep it
      if (dict.contains(cleanWord)) {
        correctedWords.add(word);
        continue;
      }

      // Otherwise, find the closest match
      String bestMatch = word;
      int minDistance = 999;
      
      // Only try to correct if the word is reasonably long (ignore 1-2 char noise)
      if (cleanWord.length > 2) {
        for (String dictWord in dict) {
          // Optimization: only compare words of roughly similar length
          if ((dictWord.length - cleanWord.length).abs() <= 2) {
            int distance = _computeDistance(cleanWord, dictWord);
            if (distance < minDistance) {
              minDistance = distance;
              bestMatch = dictWord;
            }
          }
        }
      }

      // If we found a fairly close match (distance 1 or 2 depending on length), adopt it
      if (minDistance <= max(1, cleanWord.length ~/ 3)) {
         correctedWords.add(bestMatch);
      } else {
         correctedWords.add(word); // Leave original if no confident match
      }
    }

    return correctedWords.join(' ');
  }
}
