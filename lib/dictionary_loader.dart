import 'package:flutter/services.dart' show rootBundle;

class DictionaryLoader {
  static Set<String> words = {};
  static bool isLoaded = false;

  static Future<void> load() async {
    if (isLoaded) return;

    final data = await rootBundle.loadString('assets/dictionary/words.txt');

    words = data
        .split('\n')
        .map((e) => e.trim().toLowerCase())
        .where((e) => e.isNotEmpty)
        .toSet();

    isLoaded = true;
  }
}
