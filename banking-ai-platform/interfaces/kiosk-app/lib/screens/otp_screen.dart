import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../providers/auth_provider.dart';
import '../services/auth_service.dart';
import '../widgets/otp_input_widget.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final AuthService _authService = AuthService();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  
  bool _otpSent = false;
  bool _isLoading = false;
  int _timerCount = 59;
  Timer? _countdownTimer;

  void _startTimer() {
    _timerCount = 59;
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timerCount > 0) {
        setState(() => _timerCount--);
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> _sendOtp() async {
    if (_mobileController.text.length < 10) return;
    
    setState(() => _isLoading = true);
    bool success = await _authService.sendOtp(_mobileController.text);
    setState(() {
      _isLoading = false;
      if (success) {
        _otpSent = true;
        _startTimer();
      }
    });
  }

  Future<void> _verifyOtp(String otp) async {
    setState(() => _isLoading = true);
    bool success = await _authService.verifyOtp(_mobileController.text, otp);
    setState(() => _isLoading = false);
    
    if (mounted) {
      if (success) {
        Provider.of<AuthProvider>(context, listen: false).setAuthenticated('token');
        Navigator.pushReplacementNamed(context, '/interact');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
            Provider.of<LanguageProvider>(context, listen: false)
                .translate('Invalid OTP', 'अमान्य OTP')
          ),
          backgroundColor: Colors.red,
        ));
        _otpController.clear();
      }
    }
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _mobileController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFF0F2027),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: Container(
          width: 400,
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white24),
          ),
          child: !_otpSent ? _buildMobileInput(lang) : _buildOtpInput(lang),
        ),
      ),
    );
  }

  Widget _buildMobileInput(LanguageProvider lang) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(Icons.phone_android, size: 80, color: Colors.blueAccent),
        const SizedBox(height: 20),
        Text(
          lang.translate('Mobile Verification', 'मोबाइल सत्यापन'),
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 30),
        TextField(
          controller: _mobileController,
          keyboardType: TextInputType.phone,
          style: const TextStyle(color: Colors.white, fontSize: 18),
          decoration: InputDecoration(
            prefixText: '+91 ',
            prefixStyle: const TextStyle(color: Colors.white70, fontSize: 18),
            hintText: 'XXXXXXXXXX',
            hintStyle: const TextStyle(color: Colors.white30),
            enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
            focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFFFFD700))),
          ),
        ),
        const SizedBox(height: 40),
        _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFFFD700)))
          : ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFD700),
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              onPressed: _sendOtp,
              child: Text(
                lang.translate('Send OTP', 'OTP भेजें'),
                style: const TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
      ],
    );
  }

  Widget _buildOtpInput(LanguageProvider lang) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          lang.translate('Enter the 6-digit OTP', '6-अंकीय OTP दर्ज करें'),
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Text(
          'Sent to +91 ${_mobileController.text.replaceRange(2, 7, '*****')}',
          style: const TextStyle(color: Colors.white70, fontSize: 16),
        ),
        const SizedBox(height: 30),
        OtpInputWidget(
          controller: _otpController,
          onCompleted: _verifyOtp,
        ),
        const SizedBox(height: 30),
        _isLoading
          ? const CircularProgressIndicator(color: Color(0xFFFFD700))
          : TextButton(
              onPressed: _timerCount == 0 ? _sendOtp : null,
              child: Text(
                _timerCount > 0 
                  ? lang.translate('Resend OTP in 00:${_timerCount.toString().padLeft(2, '0')}', '00:${_timerCount.toString().padLeft(2, '0')} में पुनः भेजें')
                  : lang.translate('Resend OTP', 'OTP पुनः भेजें'),
                style: TextStyle(
                  color: _timerCount == 0 ? const Color(0xFFFFD700) : Colors.white70,
                  fontSize: 16,
                ),
              ),
            ),
      ],
    );
  }
}

