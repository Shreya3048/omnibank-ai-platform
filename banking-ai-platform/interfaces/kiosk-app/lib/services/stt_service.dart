import 'package:speech_to_text/speech_to_text.dart';

class SttService {
  final SpeechToText _speech = SpeechToText();

  Future<bool> initialize({
    required Function(String) onError,
    required Function(String) onStatus,
  }) async {
    return await _speech.initialize(
      onError: (val) => onError(val.errorMsg),
      onStatus: onStatus,
    );
  }

  Future<void> startListening({
    required Function(String) onResult,
    required String currentLanguage,
  }) async {
    String localeId = currentLanguage == 'hi' ? 'hi_IN' : 'en_IN';
    
    await _speech.listen(
      onResult: (val) => onResult(val.recognizedWords),
      localeId: localeId,
      listenMode: ListenMode.confirmation,
      pauseFor: const Duration(seconds: 3),
    );
  }

  Future<void> stopListening() async {
    await _speech.stop();
  }

  bool get isListening => _speech.isListening;
}

