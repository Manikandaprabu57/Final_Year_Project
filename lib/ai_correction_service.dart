import 'dart:convert';
import 'package:http/http.dart' as http;

class AICorrectionService {

  static String normalizeOCR(String text) {
    String cleaned = text;

    // remove numbering bullets like "1. " or "2. "
    cleaned = cleaned.replaceAll(RegExp(r'\b\d+\.\s*'), '');

    // remove single letter lines
    cleaned = cleaned.replaceAll(RegExp(r'^\s*[A-Za-z]\s*$', multiLine: true), '');

    // fix spacing
    cleaned = cleaned.replaceAll(RegExp(r'\s+'), ' ');

    return cleaned.trim();
  }

  static Future<String> correctText(String text) async {

    text = normalizeOCR(text);

    final response = await http.post(
      Uri.parse("https://api.languagetool.org/v2/check"),
      body: {
        "text": text,
        "language": "en-US"
      },
    );

    final data = jsonDecode(response.body);
    List matches = data["matches"];

    String corrected = text;

    // IMPORTANT: apply corrections from end → start
    matches.sort((a, b) => b["offset"].compareTo(a["offset"]));

    for (var match in matches) {
      if (match["replacements"].isNotEmpty) {

        int start = match["offset"];
        int length = match["length"];
        String replacement = match["replacements"][0]["value"];

        corrected = corrected.replaceRange(start, start + length, replacement);
      }
    }

    return corrected;
  }
}
