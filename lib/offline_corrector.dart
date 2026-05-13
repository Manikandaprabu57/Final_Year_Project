import 'dictionary_loader.dart';

class OfflineCorrector {

  /// Clean OCR garbage characters (control chars, box-drawing symbols)
  /// Preserves normal punctuation like . , ? ! ' " etc.
  static String _normalize(String text) {
    // Remove control characters and common OCR box-drawing artifacts
    text = text.replaceAll(RegExp(r'[\x00-\x1F\x7F\u2500-\u257F\u2580-\u259F\u25A0-\u25FF\u2600-\u26FF\u2700-\u27BF]'), '');

    // Collapse multiple spaces/tabs into a single space
    text = text.replaceAll(RegExp(r'\s+'), ' ');

    return text.trim();
  }

  /// Fix common OCR mistakes using AI dictionary logic
  static String correct(String text) {

    text = _normalize(text);

    List<String> words = text.split(' ');
    List<String> corrected = [];

    for (String word in words) {

      // Strip trailing punctuation for dictionary lookup
      String punctuation = '';
      String core = word;
      final punctMatch = RegExp(r'([.,!?;:]+)$').firstMatch(core);
      if (punctMatch != null) {
        punctuation = punctMatch.group(0)!;
        core = core.substring(0, core.length - punctuation.length);
      }

      String w = core.toLowerCase();

      // If already a correct word → keep original
      if (DictionaryLoader.words.contains(w)) {
        corrected.add(word);
        continue;
      }

      // Try common OCR pattern fixes — only accept if result is a real word
      String candidate = w;
      candidate = candidate.replaceAll('1', 'i');
      candidate = candidate.replaceAll('0', 'o');
      candidate = candidate.replaceAll('5', 's');
      candidate = candidate.replaceAll('rn', 'm');

      if (DictionaryLoader.words.contains(candidate)) {
        // Use the corrected word + put the punctuation back
        corrected.add(candidate + punctuation);
      } else {
        // Also try "ifs" → "it's" separately
        String candidate2 = w.replaceAll('ifs', "it's");
        if (DictionaryLoader.words.contains(candidate2)) {
          corrected.add(candidate2 + punctuation);
        } else {
          // No fix found — keep original word as-is
          corrected.add(word);
        }
      }
    }

    String sentence = corrected.join(' ');

    // Capitalize first letter of every sentence
    sentence = sentence.replaceAllMapped(
        RegExp(r'(^\w|\.\s+\w)'),
        (m) => m.group(0)!.toUpperCase());

    return sentence;
  }
}
