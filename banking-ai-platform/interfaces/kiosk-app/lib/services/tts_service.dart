import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  final FlutterTts _tts = FlutterTts();

  Future<void> speak(String text, String language) async {
    // Determine the language config based on input
    String locale = language == 'hi' ? 'hi-IN' : 'en-IN';
    double rate = language == 'hi' ? 0.85 : 0.9;
    
    await _tts.setLanguage(locale);
    await _tts.setSpeechRate(rate);
    await _tts.setPitch(1.0);
    await _tts.setVolume(1.0);
    
    await _tts.speak(text);
  }

  Future<void> stop() async {
    await _tts.stop();
  }
}

