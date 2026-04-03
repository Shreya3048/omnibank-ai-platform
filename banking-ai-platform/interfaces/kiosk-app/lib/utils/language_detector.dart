class LanguageDetector {
  static bool isHindi(String text) {
    // Check if the text contains Devanagari characters
    final RegExp hindiRegex = RegExp(r'[\u0900-\u097F]+');
    return hindiRegex.hasMatch(text);
  }

  static String detectLanguage(String text) {
    return isHindi(text) ? 'hi' : 'en';
  }
}

