import 'package:flutter/material.dart';

enum MicState { idle, listening, processing, speaking }

class VoiceMicButton extends StatefulWidget {
  final Function(String text, String language)? onSpeechResult;
  final String currentLanguage;

  const VoiceMicButton({
    super.key,
    this.onSpeechResult,
    this.currentLanguage = 'en',
  });

  @override
  State<VoiceMicButton> createState() => _VoiceMicButtonState();
}

class _VoiceMicButtonState extends State<VoiceMicButton>
    with TickerProviderStateMixin {
  MicState _micState = MicState.idle;
  late AnimationController _pulseController;
  late AnimationController _rippleController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _ripple1;
  late Animation<double> _ripple2;
  late Animation<double> _ripple3;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.06).animate(
      CurvedAnimation(parent: _pulseController, 
                      curve: Curves.easeInOut),
    );

    _ripple1 = Tween<double>(begin: 1.0, end: 1.8).animate(
      CurvedAnimation(
        parent: _rippleController,
        curve: const Interval(0.0, 0.8, curve: Curves.easeOut),
      ),
    );
    _ripple2 = Tween<double>(begin: 1.0, end: 2.0).animate(
      CurvedAnimation(
        parent: _rippleController,
        curve: const Interval(0.1, 0.9, curve: Curves.easeOut),
      ),
    );
    _ripple3 = Tween<double>(begin: 1.0, end: 2.3).animate(
      CurvedAnimation(
        parent: _rippleController,
        curve: const Interval(0.2, 1.0, curve: Curves.easeOut),
      ),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _rippleController.dispose();
    super.dispose();
  }

  void _onTap() {
    setState(() {
      if (_micState == MicState.idle) {
        _micState = MicState.listening;
        _rippleController.repeat();
        _pulseController.stop();
      } else {
        _micState = MicState.idle;
        _rippleController.stop();
        _rippleController.reset();
        _pulseController.repeat(reverse: true);
      }
    });
  }

  Color get _buttonColor {
    switch (_micState) {
      case MicState.idle:
        return const Color(0xFF1A56DB);
      case MicState.listening:
        return const Color(0xFFDC2626);
      case MicState.processing:
        return const Color(0xFFD97706);
      case MicState.speaking:
        return const Color(0xFF059669);
    }
  }

  IconData get _buttonIcon {
    switch (_micState) {
      case MicState.idle:
        return Icons.mic;
      case MicState.listening:
        return Icons.mic;
      case MicState.processing:
        return Icons.hourglass_top;
      case MicState.speaking:
        return Icons.volume_up;
    }
  }

  String get _labelText {
    if (widget.currentLanguage == 'hi') {
      switch (_micState) {
        case MicState.idle:
          return 'बोलने के लिए टैप करें';
        case MicState.listening:
          return 'सुन रहा हूं...';
        case MicState.processing:
          return 'समझ रहा हूं...';
        case MicState.speaking:
          return 'बोल रहा हूं...';
      }
    }
    switch (_micState) {
      case MicState.idle:
        return 'Tap to Speak';
      case MicState.listening:
        return 'Listening...';
      case MicState.processing:
        return 'Processing...';
      case MicState.speaking:
        return 'Speaking...';
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 100,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: _onTap,
            child: SizedBox(
              width: 100,
              height: 100,
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  if (_micState == MicState.listening) ...[
                    AnimatedBuilder(
                      animation: _ripple3,
                      builder: (context, child) => Transform.scale(
                        scale: _ripple3.value,
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.red.withOpacity(0.15),
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                    ),
                    AnimatedBuilder(
                      animation: _ripple2,
                      builder: (context, child) => Transform.scale(
                        scale: _ripple2.value,
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.red.withOpacity(0.25),
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                    ),
                    AnimatedBuilder(
                      animation: _ripple1,
                      builder: (context, child) => Transform.scale(
                        scale: _ripple1.value,
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.red.withOpacity(0.4),
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                  AnimatedBuilder(
                    animation: _pulseAnimation,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _micState == MicState.idle 
                               ? _pulseAnimation.value 
                               : 1.0,
                        child: Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                _buttonColor,
                                _buttonColor.withOpacity(0.75),
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: _buttonColor.withOpacity(0.4),
                                blurRadius: 16,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: _micState == MicState.processing
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 3,
                              )
                            : Icon(
                                _buttonIcon,
                                color: Colors.white,
                                size: 32,
                              ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: 100,
            child: Text(
              _labelText,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
