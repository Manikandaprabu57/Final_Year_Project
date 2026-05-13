class GrammarCorrector {

  static String correct(String text) {

    text = _fixArticles(text);
    text = _fixBeVerbs(text);
    text = _fixDoVerbs(text); // [NEW]
    text = _fixPastTense(text);
    text = _fixPrepositions(text); // [NEW]
    text = _fixPlural(text);
    text = _fixQuestions(text); // [NEW]

    return text;
  }

  static String _fixArticles(String text) {
    // a apple -> an apple
    text = text.replaceAllMapped(
      RegExp(r'\b(a)\s+([aeiouAEIOU]\w*)'),
      (m) => 'an ${m[2]}',
    );
    return text;
  }

  static String _fixBeVerbs(String text) {
    // Present tense agreement
    text = text.replaceAll(RegExp(r'\bi is\b', caseSensitive: false), 'i am');
    text = text.replaceAll(RegExp(r'\bhe are\b', caseSensitive: false), 'he is');
    text = text.replaceAll(RegExp(r'\bshe are\b', caseSensitive: false), 'she is');
    text = text.replaceAll(RegExp(r'\bthey is\b', caseSensitive: false), 'they are');
    text = text.replaceAll(RegExp(r'\byou is\b', caseSensitive: false), 'you are');
    text = text.replaceAll(RegExp(r'\bwe is\b', caseSensitive: false), 'we are');
    
    // Past tense agreement (was/were)
    text = text.replaceAllMapped(
      RegExp(r'\b(you|we|they) was\b', caseSensitive: false),
      (m) => '${m[1]} were'
    );
    text = text.replaceAllMapped(
      RegExp(r'\b(i|he|she|it) were\b', caseSensitive: false),
      (m) => '${m[1]} was'
    );
    
    return text;
  }

  static String _fixDoVerbs(String text) {
    // "He don't" -> "He doesn't"
    text = text.replaceAllMapped(
      RegExp(r"\b(he|she|it) don'?t\b", caseSensitive: false),
      (m) => "${m[1]} doesn't"
    );
    
    // "They doesn't" -> "They don't"
    text = text.replaceAllMapped(
      RegExp(r"\b(i|you|we|they) doesn'?t\b", caseSensitive: false),
      (m) => "${m[1]} don't"
    );
    
    // Double negatives: "don't like no" -> "don't like any"
    text = text.replaceAll(RegExp(r"don'?t like no\b", caseSensitive: false), "don't like any");
    text = text.replaceAll(RegExp(r"doesn'?t like no\b", caseSensitive: false), "doesn't like any");
    
    return text;
  }

  static String _fixPastTense(String text) {
    // Time-based tense correction
    text = text.replaceAll(RegExp(r'\byesterday go\b', caseSensitive: false), 'yesterday went');
    text = text.replaceAll(RegExp(r'\byesterday come\b', caseSensitive: false), 'yesterday came');
    
    // "they sees" -> "they saw" (if context suggests past? or just agreement "they pass see"?)
    // "they sees" is always wrong. "they see".
    text = text.replaceAll(RegExp(r'\bthey sees\b', caseSensitive: false), 'they see');
    
    return text;
  }

  static String _fixPrepositions(String text) {
    // "for buy" -> "to buy"
    text = text.replaceAllMapped(
      RegExp(r'\bfor\s+(buy|play|go|eat|sleep|run|walk)\b', caseSensitive: false),
      (m) => 'to ${m[1]}'
    );
    return text;
  }
  
  static String _fixQuestions(String text) {
    // "Why you is" -> "Why are you"
    text = text.replaceAll(RegExp(r'\bwhy you is\b', caseSensitive: false), 'why are you');
    text = text.replaceAll(RegExp(r'\bwhy he are\b', caseSensitive: false), 'why is he');
    
    return text;
  }

  static String _fixPlural(String text) {
    // Quantity-based pluralization
    text = text.replaceAll(RegExp(r'\bmany item\b', caseSensitive: false), 'many items');
    text = text.replaceAll(RegExp(r'\bmany guest\b', caseSensitive: false), 'many guests');
    text = text.replaceAll(RegExp(r'\bmany people\b', caseSensitive: false), 'many people'); // 'people' is already plural, just safe-guard
    return text;
  }
}
