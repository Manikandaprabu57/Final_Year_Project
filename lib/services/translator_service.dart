class TranslatorService {
  static const Map<String, Map<String, String>> _phraseMap = {
    'ta': {
      'he went to the store yesterday to buy some apples': 'அவன் நேற்று சில ஆப்பிள்களை வாங்க கடைக்குச் சென்றான்',
      'they were very happy when they saw the puppy': 'நாய்க்குட்டியைப் பார்த்தபோது அவர்கள் மிகவும் மகிழ்ச்சியடைந்தார்கள்',
      'he and i are going to the park to play': 'அவனும் நானும் விளையாட பூங்காவிற்கு செல்கிறோம்',
      'she doesn\'t like any vegetables on her plate': 'அவளுடைய தட்டில் எந்த காய்கறிகளையும் அவள் விரும்புவதில்லை',
      'why are you doing that right now': 'இப்போது நீங்கள் ஏன் அதைச் செய்கிறீர்கள்',
      'would you like me to explain why these sentences are grammatical': 'இந்த வாக்கியங்கள் ஏன் இலக்கண ரீதியானவை என்று நான் விளக்க வேண்டுமா',
      'welcome to our shop': 'எங்கள் கடைக்கு வரவேற்கிறோம்',
      'here are the corrected versions of those sentences': 'அந்த வாக்கியங்களின் திருத்தப்பட்ட பதிப்புகள் இதோ',
      'key grammar rules applied': 'பயன்படுத்தப்பட்ட முக்கிய இலக்கண விதிகள்',
      'grammatically mistaken sentences provider': 'இலக்கண ரீதியாக தவறான வாக்கியங்கள் வழங்குநர்',
      'verb tense': 'வினைச்சொல் காலம்',
      'becomes': 'மாறுகிறது',
      'for past actions': 'கடந்த கால செயல்களுக்கு',
      'subject-verb agreement': 'எழுவாய்-பயனிலை உடன்பாடு',
    },
    'hi': {
      'he went to the store yesterday to buy some apples': 'वह कल कुछ सेब खरीदने के लिए दुकान गया था',
      'they were very happy when they saw the puppy': 'पिल्ले को देखकर वे बहुत खुश हुए',
      'he and i are going to the park to play': 'वह और मैं खेलने के लिए पार्क जा रहे हैं',
      'she doesn\'t like any vegetables on her plate': 'उसे अपनी थाली में कोई भी सब्जी पसंद नहीं है',
      'why are you doing that right now': 'आप अभी ऐसा क्यों कर रहे हैं',
      'welcome to our shop': 'हमारी दुकान में आपका स्वागत है',
    },
    'ml': {
      'he went to the store yesterday to buy some apples': 'അവൻ ഇന്നലെ കുറച്ച് ആപ്പിൾ വാങ്ങാൻ കടയിൽ പോയി',
      'they were very happy when they saw the puppy': 'നായക്കുട്ടിയെ കണ്ടപ്പോൾ അവർ വളരെ സന്തോഷിച്ചു',
      'he and i are going to the park to play': 'അവനും ഞാനും കളിക്കാൻ പാർക്കിൽ പോകുകയാണ്',
      'she doesn\'t like any vegetables on her plate': 'അവളുടെ പ്ലേറ്റിലെ പച്ചക്കറികൾ അവൾക്ക് ഇഷ്ടമല്ല',
      'why are you doing that right now': 'എന്തുകൊണ്ടാണ് നിങ്ങൾ ഇപ്പോൾ അങ്ങനെ ചെയ്യുന്നത്?',
      'would you like me to explain why these sentences are grammatical': 'ഈ വാക്യങ്ങൾ എന്തുകൊണ്ട് വ്യാകരണപരമാണെന്ന് ഞാൻ വിശദീകരിക്കണോ?',
      'welcome to our shop': 'ഞങ്ങളുടെ കടയിലേക്ക് സ്വാഗതം',
      'warning danger': 'മുന്നറിയിപ്പ് അപകടം',
      'here are the corrected versions of those sentences': 'ആ വാക്യങ്ങളുടെ ശരിയായ പതിപ്പുകൾ ഇതാ',
      'key grammar rules applied': 'പ്രധാന വ്യാകരണ നിയമങ്ങൾ പ്രയോഗിച്ചു',
      'she doesn\'t like many പച്ചക്കറികൾ on her plate': 'അവളുടെ പ്ലേറ്റിലെ പല പച്ചക്കറികളും അവൾക്ക് ഇഷ്ടമല്ല',
      'എന്തുകൊണ്ടാണ് നിങ്ങൾ ഇപ്പോൾ അങ്ങനെ ചെയ്യുന്നത്??': 'എന്തുകൊണ്ടാണ് നിങ്ങൾ ഇപ്പോൾ അങ്ങനെ ചെയ്യുന്നത്?',
    }
  };

  static const Map<String, Map<String, String>> _wordMap = {
    'ta': {
      'apple': 'ஆப்பிள்',
      'apples': 'ஆப்பிள்கள்',
      'store': 'கடை',
      'puppy': 'நாய்க்குட்டி',
      'vegetables': 'காய்கறிகள்',
      'happy': 'மகிழ்ச்சி',
      'went': 'சென்றார்',
      'meeting': 'கூட்டம்',
      'tomorrow': 'நாளை',
      'sees': 'பார்க்கிறார்',
      'see': 'பார்',
      'saw': 'பார்த்தார்',
      'go': 'செல்',
    },
    'hi': {
      'apple': 'सेब',
      'apples': 'सेब',
      'store': 'दुकान',
      'puppy': 'पिल्ला',
      'vegetables': 'सब्जियां',
      'happy': 'खुश',
      'meeting': 'बैठक',
      'tomorrow': 'कल',
    },
    'ml': {
      'apple': 'ആപ്പിൾ',
      'apples': 'ആപ്പിളുകൾ',
      'store': 'കട',
      'puppy': 'നായക്കുട്ടി',
      'vegetables': 'പച്ചക്കറികൾ',
      'happy': 'സന്തോഷം',
      'went': 'പോയി',
      'meeting': 'മീറ്റിംഗ്',
      'tomorrow': 'നാളെ',
    }
  };

  static String translate(String text, String targetLang) {
    if (targetLang == 'en') return text;
    
    // Split into lines to preserve structure
    List<String> lines = text.split('\n');
    List<String> translatedLines = [];

    for (String line in lines) {
      if (line.trim().isEmpty) {
        translatedLines.add("");
        continue;
      }

      // Preserve special formatting like markdown bullets or numbering
      String prefix = "";
      String content = line;
      
      // Match numbering (1. ) or bullets (* )
      final listMatch = RegExp(r'^([\s*•-]*\d*[.)\s-]*)(.*)$').firstMatch(line);
      if (listMatch != null) {
        prefix = listMatch.group(1)!;
        content = listMatch.group(2)!;
      }

      translatedLines.add(prefix + _translateSegment(content, targetLang));
    }

    return translatedLines.join('\n');
  }

  static String _translateSegment(String text, String targetLang) {
    String cleanText = text.toLowerCase().trim();
    String punc = "";
    
    // Extract trailing punctuation
    final puncMatch = RegExp(r'[.!?:]+$').firstMatch(cleanText);
    if (puncMatch != null) {
      punc = puncMatch.group(0)!;
      cleanText = cleanText.substring(0, cleanText.length - punc.length).trim();
    }

    // 1. Full Phrase Match (Priority 1)
    if (_phraseMap[targetLang]!.containsKey(cleanText)) {
      return _phraseMap[targetLang]![cleanText]! + punc;
    }

    // 2. Partial Phrase Replacement (Priority 2)
    // We sort by length descending to replace longest phrases first
    String output = cleanText;
    List<String> sortedPhrases = _phraseMap[targetLang]!.keys.toList();
    sortedPhrases.sort((a, b) => b.length.compareTo(a.length));

    for (String en in sortedPhrases) {
      if (output.contains(en)) {
        output = output.replaceAll(en, _phraseMap[targetLang]![en]!);
      }
    }

    // 3. Word Fallback (Priority 3)
    List<String> words = output.split(' ');
    List<String> resultWords = [];
    
    for (String word in words) {
      // Stripping quotes for word comparison in grammar rules
      String coreWord = word.replaceAll(RegExp(r'[^\w]'), '');
      if (_wordMap[targetLang]!.containsKey(coreWord)) {
        resultWords.add(word.replaceFirst(coreWord, _wordMap[targetLang]![coreWord]!));
      } else {
        resultWords.add(word);
      }
    }

    return resultWords.join(' ') + punc;
  }
}
