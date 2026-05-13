import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'services/levenshtein_corrector.dart';
import 'services/gemini_service.dart';
import 'services/spell_corrector.dart';
import 'services/word_segmenter.dart';
import 'services/translator_service.dart';
import 'services/tts_service.dart';
import 'services/pdf_service.dart';
import 'services/tflite_ocr_service.dart';
import 'package:flutter/services.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SpellCorrector.load();
  await TTSService.init();
  runApp(const SmartOCR());
}


class SmartOCR extends StatelessWidget {
  const SmartOCR({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart OCR',
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

enum TTSState { playing, paused, stopped }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  File? _image;
  String originalText = "";
  String correctedText = "";
  String translatedText = "";
  String statusMessage = "";
  String targetLanguage = 'ta'; // Default: Tamil
  
  // TTS State
  int? highlightIndex;
  int baseLineIndex = 0; // Tracks which line we started speaking from (for Resume)
  TTSState ttsState = TTSState.stopped;
  List<String> translatedSentences = [];

  final ImagePicker picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _initTTSHandlers();
  }

  void _initTTSHandlers() {
    TTSService.setHandlers(
      onStart: () => setState(() => ttsState = TTSState.playing),
      onComplete: () => setState(() {
        ttsState = TTSState.stopped;
        highlightIndex = null;
      }),
      onError: (err) {
        debugPrint("TTS Error: $err");
        setState(() => ttsState = TTSState.stopped);
      },
      onProgress: (text, start, end, word) {
        _updateHighlight(start);
      },
    );
  }

  void _updateHighlight(int charOffset) {
    // Calculate global offset based on baseLineIndex
    int globalOffset = 0;
    for (int i = 0; i < baseLineIndex; i++) {
      globalOffset += translatedSentences[i].length + 1;
    }
    globalOffset += charOffset;

    int currentLen = 0;
    for (int i = 0; i < translatedSentences.length; i++) {
      currentLen += translatedSentences[i].length + 1;
      if (globalOffset < currentLen) {
        if (highlightIndex != i) {
          setState(() => highlightIndex = i);
        }
        break;
      }
    }
  }

  void _startSpeaking({int fromIndex = 0}) {
    if (translatedSentences.isEmpty) return;
    
    setState(() {
      baseLineIndex = fromIndex;
      highlightIndex = fromIndex;
      ttsState = TTSState.playing;
    });

    String textToSpeak = translatedSentences.sublist(fromIndex).join('\n');
    TTSService.speak(textToSpeak, targetLanguage);
  }

  // CAMERA
  Future pickCamera() async {
    final XFile? photo = await picker.pickImage(source: ImageSource.camera);

    if (photo != null) {
      File? croppedImage = await _cropImage(File(photo.path));
      if (croppedImage != null) {
        _image = croppedImage;
        setState(() {});
        await readTextFromImage(_image!);
      }
    }
  }

  // GALLERY
  Future pickGallery() async {
    final XFile? photo = await picker.pickImage(source: ImageSource.gallery);

    if (photo != null) {
      File? croppedImage = await _cropImage(File(photo.path));
      if (croppedImage != null) {
        _image = croppedImage;
        setState(() {});
        await readTextFromImage(_image!);
      }
    }
  }

  // CROPPER
  Future<File?> _cropImage(File imageFile) async {
    final croppedFile = await ImageCropper().cropImage(
      sourcePath: imageFile.path,
      compressFormat: ImageCompressFormat.jpg,
      compressQuality: 80,
      maxWidth: 2800,
      maxHeight: 1200,
      uiSettings: [
        AndroidUiSettings(
            toolbarTitle: 'Crop Handwritten Word',
            toolbarColor: Colors.indigo,
            toolbarWidgetColor: Colors.white,
            initAspectRatio: CropAspectRatioPreset.ratio4x3,
            lockAspectRatio: false),
        IOSUiSettings(
          title: 'Crop Handwritten Word',
        ),
      ],
    );
    if (croppedFile != null) {
      return File(croppedFile.path);
    }
    return null;
  }

  // OCR + Offline AI + Translation
  Future readTextFromImage(File imageFile) async {

    setState(() {
      statusMessage = "Reading text with TFLite OCR...";
      originalText = "";
      correctedText = "";
      translatedText = "";
    });

    final inputImage = InputImage.fromFile(imageFile);
    // As per the research paper, we use ML Kit for fast extraction and let Gemini correct the "broken OCR strings".
    // We default to Latin because it captures the geometric structure of English, Tamil, and Malayalam best for Gemini to decode later.
    final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
    final RecognizedText result = await textRecognizer.processImage(inputImage);

    String recognizedText = result.text;

    // If ML Kit failed to find anything (e.g., highly stylistic single word), fallback to our custom TFLite model
    if (recognizedText.trim().isEmpty) {
      setState(() {
         statusMessage = "ML Kit found nothing. Trying Custom TF Lite...";
      });
      recognizedText = await TFLiteOCRService.recognizeText(imageFile);
    }
    
    setState(() {
      originalText = recognizedText;
      statusMessage = "Segmenting words...";
    });

    // Clean up ML Kit
    textRecognizer.close();

    setState(() {
      statusMessage = "Optimizing with AI...";
    });

    String finalCorrected;
    try {
      // 1. Prioritize Online Gemini Vision OCR Correction
      // We pass the raw recognized text (as fallback context) AND the raw image directly to Gemini.
      finalCorrected = await GeminiService.correct(recognizedText, imageFile: imageFile);
    } catch (e) {
      debugPrint("Gemini Fallback Triggered: $e");
      
      String errorMsg = e.toString();
      if (errorMsg.contains("Gemini Quota Exceeded") || errorMsg.contains("Invalid or Expired") || errorMsg.contains("Gemini API Error")) {
        setState(() {
          statusMessage = "API Error: ${errorMsg.replaceAll("Exception: ", "")}";
          correctedText = "API Error:\n${errorMsg.replaceAll("Exception: ", "")}\n\nCheck Google Cloud for quota limits.";
          translatedText = "Translation skipped due to API error.";
        });
        return; // Halt pipeline here so user sees the error explicitly
      }

      // 2. Fallback to Offline Pipeline if API Fails (e.g. No Internet connection)
      setState(() {
        statusMessage = "AI Offline. Segmenting words locally...";
      });

      // Pre-process raw text
      String preprocessed = _preprocess(recognizedText);

      // Segmentation
      String segmented = WordSegmenter.segment(preprocessed);

      setState(() {
        statusMessage = "Applying Offline Dictionaries...";
      });

      // Spell Correction & Levenshtein
      String corrected = SpellCorrector.correctText(segmented);
      finalCorrected = LevenshteinCorrector.correctSentence(corrected);
    }

    // 5. Translation Phase
  setState(() {
    statusMessage = "Translating...";
    correctedText = finalCorrected;
  });

    String translated;
    try {
      // Try High-Quality Online Translation (Gemini)
      translated = await GeminiService.translate(finalCorrected, targetLanguage);
    } catch (e) {
      debugPrint("Online Translation Failed: $e");
      String errorMsg = e.toString();
      
      if (errorMsg.contains("Gemini Quota Exceeded") || errorMsg.contains("Invalid or Expired") || errorMsg.contains("Gemini API Error")) {
        setState(() {
           translatedText = "Translation API Error:\n${errorMsg.replaceAll("Exception: ", "")}\n\nCheck your Quota limits.";
           statusMessage = "Translation API Error";
        });
        return; // Halt here
      }
      
      // Fallback to Offline Rules
      translated = TranslatorService.translate(finalCorrected, targetLanguage);
    }

    setState(() {
      translatedText = translated;
      translatedSentences = translated.split('\n').where((s) => s.trim().isNotEmpty).toList();
      statusMessage = "Done";
    });
  }

  Future<void> _downloadPdf() async {
    if (originalText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("No text to export")));
      return;
    }

    setState(() => statusMessage = "Generating PDF...");
    
    try {
      String langName = targetLanguage == 'ta' ? 'Tamil' : 
                        targetLanguage == 'hi' ? 'Hindi' : 
                        targetLanguage == 'ml' ? 'Malayalam' : 'English';
                        
      await PdfService.generateAndOpenPdf(
        original: originalText,
        corrected: correctedText,
        translated: translatedText,
        language: langName,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error generating PDF: $e")));
      }
    } finally {
      if (mounted) {
        setState(() => statusMessage = "Done");
      }
    }
  }

  /// Cleans raw OCR output (fixes newlines, removes noise)
  String _preprocess(String raw) {
    String text = raw;

    // Remove AI-thinking markers and markdown leftovers
    text = text.replaceAll(RegExp(r'<thinking>.*?</thinking>', dotAll: true), '');
    text = text.replaceAll(RegExp(r'Show thinking.*?\n', caseSensitive: false), '');
    text = text.replaceAll(RegExp(r'```.*?```', dotAll: true), '');
    text = text.replaceAll(RegExp(r'^ni$', multiLine: true), '');

    // 1. Replace newlines with spaces (for spell correction context)
    text = text.replaceAll('\n', ' ');

    // 2. Remove common OCR noise artifacts
    text = text.replaceAll(RegExp(r'[•|]'), '');
    text = text.replaceAll('::', ':');

    // 3. Collapse multiple spaces
    text = text.replaceAll(RegExp(r'\s+'), ' ');

    return text.trim();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50], // Light modern background
      appBar: AppBar(
        title: const Text("Smart OCR Translator", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (translatedText.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.picture_as_pdf, color: Colors.indigo),
              onPressed: _downloadPdf,
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),

              // Image Section (Rounded & Soft Shadow)
              Center(
                child: Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 15, spreadRadius: 5),
                    ],
                  ),
                  child: _image == null
                      ? const Center(child: Text("No image selected", style: TextStyle(color: Colors.grey)))
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: Image.file(_image!, fit: BoxFit.cover),
                        ),
                ),
              ),

              const SizedBox(height: 20),

              // Action Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                   _buildActionButton("Camera", Icons.camera_alt, pickCamera, Colors.indigo),
                   _buildActionButton("Gallery", Icons.photo_library, pickGallery, Colors.indigoAccent),
                ],
              ),

              const SizedBox(height: 25),

              // Language Selector
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: targetLanguage,
                    isExpanded: true,
                    icon: const Icon(Icons.language, color: Colors.indigo),
                    items: const [
                      DropdownMenuItem(value: 'en', child: Text("Target: English")),
                      DropdownMenuItem(value: 'ta', child: Text("Target: Tamil (தமிழ்)")),
                      DropdownMenuItem(value: 'hi', child: Text("Target: Hindi (हिन्दी)")),
                      DropdownMenuItem(value: 'ml', child: Text("Target: Malayalam (മലയാളം)")),
                    ],
                    onChanged: (val) {
                      setState(() {
                         targetLanguage = val!;
                         if (correctedText.isNotEmpty) {
                           translatedText = TranslatorService.translate(correctedText, targetLanguage);
                         }
                      });
                    },
                  ),
                ),
              ),

              if (statusMessage.isNotEmpty && statusMessage != "Done")
                Padding(
                  padding: const EdgeInsets.only(top: 15),
                  child: Center(child: Chip(label: Text(statusMessage), backgroundColor: Colors.indigo[50])),
                ),

              const SizedBox(height: 25),

              if (originalText.isNotEmpty) _buildResultCard("Original Text", originalText, Colors.black87),
              if (correctedText.isNotEmpty) _buildResultCard("Corrected (AI/Rules)", correctedText, Colors.indigo),
              if (translatedText.isNotEmpty) _buildTranslatedCard(),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTranslatedCard() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, spreadRadius: 2),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Translated", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.green)),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.content_copy, size: 20, color: Colors.grey),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: translatedText));
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Copied to clipboard")));
                    },
                  ),
                  IconButton(
                    icon: Icon(
                      ttsState == TTSState.playing ? Icons.pause : Icons.play_arrow,
                      size: 24,
                      color: ttsState == TTSState.playing ? Colors.indigo : Colors.grey,
                    ),
                    onPressed: () {
                      if (ttsState == TTSState.playing) {
                        TTSService.stop(); // Android 'pause' is often 'stop' anyway
                        setState(() => ttsState = TTSState.paused);
                      } else if (ttsState == TTSState.paused) {
                        _startSpeaking(fromIndex: highlightIndex ?? 0);
                      } else {
                        _startSpeaking(fromIndex: 0);
                      }
                    },
                  ),
                  if (ttsState != TTSState.stopped)
                    IconButton(
                      icon: const Icon(Icons.stop, size: 24, color: Colors.red),
                      onPressed: () {
                        TTSService.stop();
                        setState(() {
                          ttsState = TTSState.stopped;
                          highlightIndex = null;
                          baseLineIndex = 0;
                        });
                      },
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Highlightable Text
          RichText(
            text: TextSpan(
              style: const TextStyle(fontSize: 18, height: 1.4, color: Colors.black),
              children: translatedSentences.asMap().entries.map((entry) {
                int idx = entry.key;
                String text = entry.value;
                bool isHighlighted = highlightIndex == idx;
                
                return TextSpan(
                  text: "$text\n",
                  style: TextStyle(
                    backgroundColor: isHighlighted ? Colors.yellow.withValues(alpha: 0.3) : null,
                    fontWeight: isHighlighted ? FontWeight.bold : FontWeight.normal,
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(String label, IconData icon, VoidCallback onPressed, Color color) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, color: Colors.white),
      label: Text(label, style: const TextStyle(color: Colors.white)),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
    );
  }

  Widget _buildResultCard(String title, String content, Color titleColor, {bool showActions = false}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, spreadRadius: 2),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: titleColor)),
              if (showActions)
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.content_copy, size: 20, color: Colors.grey),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: content));
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Copied to clipboard")));
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.volume_up, size: 20, color: Colors.grey),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Speech coming soon...")));
                      },
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(content, style: const TextStyle(fontSize: 18, height: 1.4)),
        ],
      ),
    );
  }
}
