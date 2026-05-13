class ContextRewriter {

  static String rewrite(String text) {

    text = _meetingContext(text);
    text = _announcementContext(text);
    text = _warningContext(text);

    return text;
  }

  static String _meetingContext(String text) {
    if (text.toLowerCase().contains("meeting tomorrow")) {
      return text.replaceAll(
        RegExp(r'meeting tomorrow', caseSensitive: false),
        "The meeting is scheduled for tomorrow"
      );
    }
    return text;
  }

  static String _announcementContext(String text) {
    // "welcome shop" logic
    if (text.toLowerCase().contains("welcome") && text.toLowerCase().contains("shop")) {
      // Avoid double welcome if already fixed
      if (!text.toLowerCase().contains("welcome to our shop")) {
         return "Welcome to our shop. $text";
      }
    }
    return text;
  }

  static String _warningContext(String text) {
    if (text.toLowerCase().contains("danger") && !text.toLowerCase().contains("warning")) {
      return "Warning! $text";
    }
    return text;
  }
}
