import 'package:flutter_tts/flutter_tts.dart';

class TTSService {
  static final FlutterTts _tts = FlutterTts();
  
  static Future<void> init() async {
    // Basic settings
    await _tts.setVolume(1.0);
    await _tts.setSpeechRate(0.5);
    await _tts.setPitch(1.0);
  }

  static Future<void> speak(String text, String langCode) async {
    String ttsLang;
    switch (langCode) {
      case 'ta': ttsLang = 'ta-IN'; break;
      case 'hi': ttsLang = 'hi-IN'; break;
      case 'ml': ttsLang = 'ml-IN'; break;
      default: ttsLang = 'en-US';
    }

    await _tts.setLanguage(ttsLang);
    await _tts.speak(text);
  }

  static Future<void> stop() async {
    await _tts.stop();
  }

  static void setHandlers({
    required Function() onStart,
    required Function() onComplete,
    required Function(String error) onError,
    required Function(String text, int start, int end, String word) onProgress,
  }) {
    _tts.setStartHandler(onStart);
    _tts.setCompletionHandler(onComplete);
    _tts.setErrorHandler((msg) => onError(msg));
    _tts.setProgressHandler((text, start, end, word) => onProgress(text, start, end, word));
  }
}
