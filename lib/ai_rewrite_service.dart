import 'offline_corrector.dart';

class AIRewriteService {
  static Future<String> rewrite(String text) async {
    if (text.trim().isEmpty) {
      return "No text detected";
    }
    
    // Using offline dictionary-based correction
    return OfflineCorrector.correct(text);
  }
}
