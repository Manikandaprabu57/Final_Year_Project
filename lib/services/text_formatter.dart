class TextFormatter {

  static String format(String text) {

    if (text.trim().isEmpty) return text;

    // remove multiple spaces
    text = text.replaceAll(RegExp(r'\s+'), ' ');

    // fix line breaks from OCR
    text = text.replaceAll('\n', ' ');

    // lowercase everything first
    text = text.toLowerCase();

    // Capitalize sentences
    text = _capitalizeSentences(text);

    // add period if missing
    if (!text.endsWith('.') && !text.endsWith('?') && !text.endsWith('!')) {
      text += '.';
    }

    return text;
  }

  static String _capitalizeSentences(String text) {

    List<String> sentences = text.split(RegExp(r'(?<=[.!?])\s+'));

    sentences = sentences.map((s) {
      s = s.trim();
      if (s.isEmpty) return s;
      return s[0].toUpperCase() + s.substring(1);
    }).toList();

    return sentences.join(' ');
  }
}
