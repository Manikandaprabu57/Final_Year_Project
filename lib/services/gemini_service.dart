import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../api_key.dart';

class GeminiService {
  
  static const _baseUrl = "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent";

  /// Corrects grammar and context using Gemini AI.
  /// Returns null if API call fails or key is invalid.
  static Future<String> correct(String text, {File? imageFile}) async {
    
    if (geminiApiKey == "YOUR_API_KEY_HERE" || geminiApiKey.isEmpty) {
      throw Exception("API Key is missing! Check lib/api_key.dart");
    }

    List<Map<String, dynamic>> partsList = [
      {
        "text": "You are a master linguistic OCR engine. Your job is to extract the handwritten or printed text directly from the attached image. Some preliminary broken OCR text is provided here for context: \"$text\". Extract and reconstruct the actual text into a natural, human-readable sentence in its original language (Tamil, Hindi, Malayalam, or English). Keep the exact original meaning. Do not add explanations or markdown, just return the pure corrected text:"
      }
    ];

    if (imageFile != null && imageFile.existsSync()) {
      final bytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(bytes);
      partsList.add({
        "inline_data": {
          "mime_type": "image/jpeg",
          "data": base64Image
        }
      });
    }

    try {
      final url = Uri.parse("$_baseUrl?key=$geminiApiKey");
      
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "contents": [{
            "parts": partsList
          }]
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['candidates'] != null && data['candidates'].isNotEmpty) {
           return data['candidates'][0]['content']['parts'][0]['text'];
        }
        throw Exception("API returned empty candidates.");
      } else if (response.statusCode == 429) {
        throw Exception("Gemini Quota Exceeded (Wait 1 minute).");
      } else if (response.statusCode == 400) {
        throw Exception("Invalid or Expired API Key.");
      } else {
        throw Exception("Gemini API Error: ${response.statusCode}");
      }
    } catch (e) {
      if (e.toString().contains("Gemini")) rethrow;
      throw Exception("Connection Failed: $e");
    }
  }

  /// Translates text using Gemini AI.
  static Future<String> translate(String text, String targetLang) async {
    if (geminiApiKey == "YOUR_API_KEY_HERE" || geminiApiKey.isEmpty) {
      throw Exception("API Key is missing!");
    }

    String langName = targetLang == 'ta' ? 'Tamil' : 
                      targetLang == 'hi' ? 'Hindi' : 
                      targetLang == 'ml' ? 'Malayalam' : 'English';

    try {
      final url = Uri.parse("$_baseUrl?key=$geminiApiKey");
      
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "contents": [{
            "parts": [{
              "text": "Translate the following text into natural, fluent $langName. The input might contain phonetic spellings or mixed English and regional language words; interpret them accurately based on context. Return only the translated text:\n\n$text"
            }]
          }]
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['candidates'] != null && data['candidates'].isNotEmpty) {
           return data['candidates'][0]['content']['parts'][0]['text'];
        }
        throw Exception("API returned empty candidates.");
      } else if (response.statusCode == 429) {
        throw Exception("Gemini Quota Exceeded (Wait 1 minute).");
      } else if (response.statusCode == 400) {
        throw Exception("Invalid or Expired API Key.");
      } else {
        throw Exception("Gemini API Error: ${response.statusCode}");
      }
    } catch (e) {
      if (e.toString().contains("Gemini") || e.toString().contains("Invalid")) rethrow;
      throw Exception("Connection Failed: $e");
    }
  }

  static Future<String> listModels() async {
    if (geminiApiKey == "YOUR_API_KEY_HERE" || geminiApiKey.isEmpty) {
      return "API Key Missing";
    }
    try {
      final url = Uri.parse("https://generativelanguage.googleapis.com/v1beta/models?key=$geminiApiKey");
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return jsonEncode(data); // Return full JSON to see available models
      } else {
        return "Error ${response.statusCode}: ${response.body}";
      }
    } catch (e) {
      return "Exception: $e";
    }
  }
}
