class TextCorrection {

  static String clean(String input) {

    String text = input;

    // Common OCR mistakes
    Map<String, String> fixes = {
      "0": "O",
      "1": "I",
      "5": "S",
      "rn": "m",
      "|": "I",
      "l ": "I ",
      " teh ": " the ",
      " adn ": " and ",
      " frst ": " first ",
      " ths ": " this ",
      " A1 ": " AI ",
    };

    fixes.forEach((wrong, correct) {
      text = text.replaceAll(wrong, correct);
    });

    // Remove extra spaces
    text = text.replaceAll(RegExp(r'\s+'), ' ');

    return text.trim();
  }
}
