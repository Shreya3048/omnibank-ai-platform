import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';

enum VoiceState { idle, listening, processing, speaking, error }

class VoiceAssistantWidget extends StatefulWidget {
  final VoiceState state;
  final String text;
  final VoidCallback onMicTap;

  const VoiceAssistantWidget({
    super.key,
    required this.state,
    required this.text,
    required this.onMicTap,
  });

  @override
  State<VoiceAssistantWidget> createState() => _VoiceAssistantWidgetState();
}

class _VoiceAssistantWidgetState extends State<VoiceAssistantWidget> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _rippleController;
  
  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    
    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _rippleController.dispose();
    super.dispose();
  }

  Widget _buildRipple(double delay) {
    return AnimatedBuilder(
      animation: _rippleController,
      builder: (context, child) {
        double value = (_rippleController.value + delay) % 1.0;
        return Opacity(
          opacity: 1.0 - value,
          child: Transform.scale(
            scale: 1.0 + (value * 2.0), // Expands out
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.redAccent.withOpacity(0.5), width: 2),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageProvider>(context);

    bool isListening = widget.state == VoiceState.listening;
    bool isProcessing = widget.state == VoiceState.processing;
    bool isSpeaking = widget.state == VoiceState.speaking;
    
    Color buttonColor = isListening ? Colors.redAccent : Colors.blueAccent;
    IconData icon = Icons.mic;
    
    if (isProcessing) icon = Icons.hourglass_empty;
    if (isSpeaking) icon = Icons.volume_up;
    if (widget.state == VoiceState.error) icon = Icons.error;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (widget.state != VoiceState.idle)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            margin: const EdgeInsets.only(bottom: 20, right: 10),
            constraints: const BoxConstraints(maxWidth: 300),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(5),
              ),
              boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 5))],
            ),
            child: Text(
              widget.text,
              style: const TextStyle(fontSize: 16, color: Colors.black87),
            ),
          ),
          
        Stack(
          alignment: Alignment.center,
          children: [
            if (isListening) ...[
              _buildRipple(0.0),
              _buildRipple(0.33),
              _buildRipple(0.66),
            ] else if (widget.state == VoiceState.idle) ...[
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  return Transform.scale(
                    scale: 1.0 + (_pulseController.value * 0.1),
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.blueAccent.withOpacity(0.2),
                      ),
                    ),
                  );
                },
              )
            ],
            
            GestureDetector(
              onTap: widget.onMicTap,
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: buttonColor,
                  boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 8, offset: Offset(0, 4))],
                ),
                child: isProcessing 
                    ? const Padding(
                        padding: EdgeInsets.all(20.0),
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                      )
                    : Icon(icon, color: Colors.white, size: 36),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

