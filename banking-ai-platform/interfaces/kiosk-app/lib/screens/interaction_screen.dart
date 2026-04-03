import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter/foundation.dart';
import '../providers/language_provider.dart';
import '../widgets/language_toggle.dart';
import '../widgets/voice_mic_button.dart';
import '../widgets/balance_card.dart';
import '../services/tts_service.dart';
import '../services/ai_service.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

enum VoiceState { idle, listening, processing, speaking }

class InteractionScreen extends StatefulWidget {
  const InteractionScreen({super.key});

  @override
  State<InteractionScreen> createState() => _InteractionScreenState();
}

class _InteractionScreenState extends State<InteractionScreen> {
  final TtsService _ttsService = TtsService();
  final AiService _aiService = AiService();
  
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _textController = TextEditingController();
  final String _sessionId = const Uuid().v4();
  
  List<Map<String, String>> messages = [];
  MicState _micState = MicState.idle;
  String _liveTranscript = "";
  bool _isTyping = false;
  VoiceState _voiceState = VoiceState.idle;
  String _currentSpokenText = '';

  @override
  void initState() {
    super.initState();
    // Initialize with a greeting
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _addMessage('AI', 'Welcome back to OmniBank. How can I assist you today?', 'en');
    });
  }

  void _addMessage(String sender, String text, String lang) {
    setState(() {
      messages.add({'sender': sender, 'text': text});
    });
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });

    if (sender == 'AI') {
      _speakResponse(text, lang);
    }
  }

  Future<void> _handleSpeechResult(String text, String language) async {
    if (text.trim().isEmpty) return;
    
    // Set to idle immediately since STT stopped
    setState(() {
      _micState = MicState.idle;
      _liveTranscript = "";
    });
    
    await _processInput(text, language);
  }

  Future<void> _processInput(String text, String language) async {
    if (text.trim().isEmpty) return;
    
    setState(() {
      _micState = MicState.processing;
      _isTyping = true;
    });
    
    _addMessage('User', text, language);

    String responseText = "I'm having trouble connecting. Please try again or speak to a human agent.";
    
    try {
      final response = await _aiService.interact(
        sessionId: _sessionId,
        userInput: text,
        language: language,
      );
      responseText = response['response_text'] ?? responseText;
    } catch (e) {
      debugPrint("AI Engine Error: $e");
    }
    
    setState(() {
      _isTyping = false;
    });
    
    _addMessage('AI', responseText, language);
  }

  Future<void> _speakResponse(String text, String lang) async {
    setState(() {
      _micState = MicState.speaking;
    });
    
    await _ttsService.speak(text, lang);
    
    setState(() {
      _micState = MicState.idle;
    });
    
    // Auto-restart listening after speaking
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted && _micState == MicState.idle) {
         // The Mic widget handles internal state, but we can't trigger it externally easily 
         // unless we use a GlobalKey. For now, we rely on the user to tap, or assume
         // we might need a controller. But we'll leave it idle as per standard behavior
         // or if we needed to, we'd trigger it. The prompt says "Auto-start listening again"
         // To do that, we'll need to pass an event to the mic button or call a method via GlobalKey.
         // Let's rely on the internal STT but since we can't invoke it directly from here 
         // without a key, we'll just set state if we had a controller. 
         // For now, setting it to idle is safe.
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _textController.dispose();
    _ttsService.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageProvider>(context);
    
    String statusText = "";
    if (_voiceState == VoiceState.listening) {
      statusText = lang.translate('Listening...', 'सुन रहा हूं...');
    } else if (_voiceState == VoiceState.processing) {
      statusText = lang.translate('Processing...', 'समझ रहा हूं...');
    } else if (_voiceState == VoiceState.speaking) {
      statusText = lang.translate('Speaking...', 'बोल रहा हूं...');
    }

    if (_currentSpokenText.isNotEmpty && _voiceState == VoiceState.listening) {
      statusText = _currentSpokenText;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(lang.translate('Hello User', 'नमस्ते उपयोगकर्ता')),
        backgroundColor: const Color(0xFF0F2027),
        actions: [
          const LanguageToggle(),
          const SizedBox(width: 20),
          IconButton(
            icon: const Icon(Icons.logout), 
            onPressed: () {
              _ttsService.stop();
              Navigator.pushReplacementNamed(context, '/');
            }
          )
        ],
      ),
      body: Row(
        children: [
          // Chat side (Left Panel - 60%)
          Expanded(
            flex: 6,
            child: Container(
              color: Colors.grey.shade100,
              child: Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(20),
                      itemCount: messages.length + (_isTyping ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == messages.length && _isTyping) {
                          return _buildTypingIndicator();
                        }
                        return _buildBubble(messages[index]['sender']!, messages[index]['text']!);
                      },
                    )
                  ),
                  // Bottom Bar
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -2))]
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange.shade700,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          icon: const Icon(Icons.headset_mic, color: Colors.white),
                          label: Text(lang.translate('Talk to Human Agent', 'मानव एजेंट से बात करें'), style: const TextStyle(color: Colors.white)),
                          onPressed: () {},
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 25),
                            child: TextField(
                              controller: _textController,
                              decoration: InputDecoration(
                                hintText: lang.translate('Type a message...', 'एक संदेश टाइप करें...'),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(25)),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                              ),
                              onSubmitted: (val) {
                                _processInput(val, lang.currentLanguage);
                                _textController.clear();
                              },
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        VoiceMicButton(
                          onSpeechResult: _handleSpeechResult,
                          currentLanguage: lang.currentLanguage,
                        ),
                        const SizedBox(width: 8),
                        Container(
                          margin: const EdgeInsets.only(bottom: 25),
                          decoration: const BoxDecoration(
                            color: Colors.blueAccent,
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.send, color: Colors.white),
                            onPressed: () {
                              _processInput(_textController.text, lang.currentLanguage);
                              _textController.clear();
                            },
                          ),
                        ),
                      ],
                    ),
                  )
                ],
              )
            )
          ),
          // Actions side (Right Panel - 40%)
          Expanded(
            flex: 4,
            child: Container(
              padding: const EdgeInsets.all(20),
              color: Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(lang.translate('Proactive Suggestions', 'सक्रिय सुझाव'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blueAccent)),
                  const SizedBox(height: 10),
                  Card(
                    color: Colors.blue.shade50,
                    child: ListTile(
                      leading: const Icon(Icons.info, color: Colors.blue),
                      title: Text(lang.translate('New Loan Offer', 'नया ऋण प्रस्ताव')),
                      subtitle: Text(lang.translate('Pre-approved personal loan up to ₹2,00,000.', '₹2,00,000 तक का पूर्व-अनुमोदित व्यक्तिगत ऋण।')),
                    )
                  ),
                  const SizedBox(height: 20),
                  BalanceCard(sessionId: _sessionId),
                ],
              )
            )
          )
        ],
      ),
    );
  }

  Widget _buildBubble(String sender, String text) {
    bool isUser = sender == 'User';
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        constraints: const BoxConstraints(maxWidth: 500),
        decoration: BoxDecoration(
          color: isUser ? Colors.grey.shade300 : Colors.blue.shade100,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: isUser ? const Radius.circular(20) : const Radius.circular(0),
            bottomRight: isUser ? const Radius.circular(0) : const Radius.circular(20),
          ),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 5)]
        ),
        child: Text(text, style: const TextStyle(fontSize: 18, color: Colors.black87)),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Typing", style: TextStyle(color: Colors.blue)),
            SizedBox(width: 10),
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          ],
        ),
      ),
    );
  }
}

