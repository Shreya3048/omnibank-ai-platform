import 'dart:convert';
import 'package:http/http.dart' as http;

class AiService {
  static const String kApiBase = 'http://localhost:8000';

  Future<Map<String, dynamic>> interact({
    required String sessionId,
    required String userInput,
    required String language,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$kApiBase/api/v1/interact'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'session_id': sessionId,
          'channel': 'kiosk',
          'user_input': userInput,
          'modality': 'voice',
          'language': language,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {
          'response_text': language == 'hi' 
              ? 'क्षमा करें, मैं अभी आपकी बात नहीं समझ सका।' 
              : 'Sorry, I could not understand you right now.',
          'intent': 'error'
        };
      }
    } catch (e) {
      return {
        'response_text': language == 'hi' 
            ? 'क्षमा करें, सर्वर से संपर्क नहीं हो पा रहा है।' 
            : 'Sorry, unable to contact the server.',
        'intent': 'error'
      };
    }
  }
}

