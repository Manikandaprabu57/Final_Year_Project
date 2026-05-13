import 'package:flutter/services.dart';

class NativeAIService {

  static const MethodChannel _channel =
      MethodChannel('smart_ocr_ai_channel');

  static Future<String> rewrite(String text) async {
    try {
      final String result = await _channel.invokeMethod(
        'rewriteText',
        {'text': text},
      );
      return result;
    } catch (e) {
      return "AI error: $e";
    }
  }
}
