import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';
import 'package:http/http.dart' as http;

class PdfService {
  static final Map<String, pw.Font> _fontCache = {};

  static Future<void> generateAndOpenPdf({
    required String original,
    required String corrected,
    required String translated,
    required String language,
  }) async {
    final pdf = pw.Document();

    // Pre-load common fonts used in this project
    await _preloadFonts(['Tamil', 'Malayalam', 'Hindi']);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return [
            pw.Header(
              level: 0,
              child: pw.Text("Smart OCR Translator Report", 
                style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold))
            ),
            pw.SizedBox(height: 20),
            
            _buildSection("Original Text", original),
            pw.SizedBox(height: 15),
            
            _buildSection("Corrected Text (AI/Rules)", corrected),
            pw.SizedBox(height: 15),
            
            _buildSection("Translated Text ($language)", translated),
            
            pw.Footer(
              margin: const pw.EdgeInsets.only(top: 20),
              trailing: pw.Text("Generated on ${DateTime.now().toString().split('.')[0]}")
            )
          ];
        },
      ),
    );

    // Save and open
    final output = await getTemporaryDirectory();
    final file = File("${output.path}/SmartOCR_Report_${DateTime.now().millisecondsSinceEpoch}.pdf");
    await file.writeAsBytes(await pdf.save());
    await OpenFilex.open(file.path);
  }

  static Future<void> _preloadFonts(List<String> langs) async {
    for (var lang in langs) {
      if (!_fontCache.containsKey(lang)) {
        final font = await _loadFontForLanguage(lang);
        if (font != null) _fontCache[lang] = font;
      }
    }
  }

  static pw.Widget _buildSection(String title, String content) {
    // Detect which font to use for this specific content
    pw.Font? font = _detectFont(content);
    
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(title, style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.indigo)),
        pw.Divider(color: PdfColors.indigo),
        pw.Text(content, style: pw.TextStyle(fontSize: 12, font: font, lineSpacing: 2)),
      ],
    );
  }

  static pw.Font? _detectFont(String text) {
    // Check for character ranges
    for (int i = 0; i < text.length; i++) {
      int code = text.codeUnitAt(i);
      if (code >= 0x0B80 && code <= 0x0BFF) return _fontCache['Tamil'];
      if (code >= 0x0D00 && code <= 0x0D7F) return _fontCache['Malayalam'];
      if (code >= 0x0900 && code <= 0x097F) return _fontCache['Hindi'];
    }
    return null; // Latin/Default
  }

  static Future<pw.Font?> _loadFontForLanguage(String lang) async {
    String url;
    String fileName;
    
    if (lang == 'Tamil') {
      url = "https://github.com/googlefonts/noto-fonts/raw/main/hinted/ttf/NotoSansTamil/NotoSansTamil-Regular.ttf";
      fileName = "noto_tamil.ttf";
    } else if (lang == 'Malayalam') {
      url = "https://github.com/googlefonts/noto-fonts/raw/main/hinted/ttf/NotoSansMalayalam/NotoSansMalayalam-Regular.ttf";
      fileName = "noto_malayalam.ttf";
    } else if (lang == 'Hindi') {
      url = "https://github.com/googlefonts/noto-fonts/raw/main/hinted/ttf/NotoSansDevanagari/NotoSansDevanagari-Regular.ttf";
      fileName = "noto_hindi.ttf";
    } else {
      return null;
    }

    try {
      final cacheDir = await getTemporaryDirectory();
      final file = File("${cacheDir.path}/$fileName");
      
      if (!await file.exists()) {
        final res = await http.get(Uri.parse(url));
        if (res.statusCode == 200) await file.writeAsBytes(res.bodyBytes);
      }
      return pw.Font.ttf(file.readAsBytesSync().buffer.asByteData());
    } catch (e) {
      return null;
    }
  }
}
