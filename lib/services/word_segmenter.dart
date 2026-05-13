import 'spell_corrector.dart';

class WordSegmenter {

  static String segment(String text) {
    List<String> tokens = text.split(RegExp(r'\s+'));

    List<String> result = [];

    for (String token in tokens) {
      result.add(_processToken(token));
    }

    return result.join(' ');
  }

  static String _processToken(String token) {
    // Extract only alphabetic part
    final match = RegExp(r'([a-zA-Z]+)').firstMatch(token);
    
    if (match == null) return token;
    
    String word = match.group(0)!;
    int start = match.start;
    int end = match.end;
    
    // Segment if word looks like it might be merged (6+ chars)
    if (word.length >= 6 && !SpellCorrector.dictionary.contains(word.toLowerCase())) {
      String segmented = _splitLongWord(word);
      
      // Only use segmented version if it actually split the word
      if (segmented.contains(' ')) {
        return token.substring(0, start) + segmented + token.substring(end);
      }
    }
    
    return token;
  }

  static String _splitLongWord(String word) {
    word = word.toLowerCase();

    List<String> best = _search(word, 0);

    return best.join(' ');
  }

  static List<String> _search(String text, int depth) {
    
    // Prevent deep recursion for performance
    if (depth > 6) return [text];
    
    // If it's in dictionary, keep it
    if (SpellCorrector.dictionary.contains(text)) return [text];
    
    // If too short to split meaningfully
    if (text.length < 4) return [text];

    List<String> bestSplit = [text];
    int bestScore = 999;

    // Try splitting at different positions (at least 3 chars each side)
    for (int i = 3; i < text.length - 2; i++) {

      String left = text.substring(0, i);
      String right = text.substring(i);

      if (SpellCorrector.dictionary.contains(left)) {
        List<String> rightSplit = _search(right, depth + 1);

        // Count number of recognized words in split
        int recognizedWords = rightSplit.where((w) => 
          w.length >= 2 && SpellCorrector.dictionary.contains(w)
        ).length + 1;

        // Score: 0 means ALL parts are valid words. >0 means some parts are unknown.
        int score = (rightSplit.length + 1) - recognizedWords; // should be 0 for perfect split

        if (score < bestScore) {
          bestScore = score;
          bestSplit = [left, ...rightSplit];
        }
        
        // Perfect split found (all words in dictionary)
        if (bestScore == 0) break;
      }
    }
    
    // STRICT MODE: If we didn't find a perfect split (score 0), 
    // prefer keeping the original word only if it's relatively short.
    // For very long strings (likely mashed sentences), take the best split we found.
    if (bestScore > 0 && text.length < 20) return [text];

    return bestSplit;
  }
}
