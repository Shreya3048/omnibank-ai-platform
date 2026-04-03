import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lottie/lottie.dart';
import '../providers/language_provider.dart';
import '../providers/auth_provider.dart';
import '../services/auth_service.dart';

class BiometricScreen extends StatefulWidget {
  const BiometricScreen({super.key});

  @override
  State<BiometricScreen> createState() => _BiometricScreenState();
}

class _BiometricScreenState extends State<BiometricScreen> with SingleTickerProviderStateMixin {
  final AuthService _authService = AuthService();
  bool _isVerifying = false;
  bool _hasError = false;
  late AnimationController _shakeController;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _startBiometricFlow();
  }

  Future<void> _startBiometricFlow() async {
    setState(() => _isVerifying = true);
    
    String? token = await _authService.authenticateBiometric();
    
    if (!mounted) return;
    
    if (token != null) {
      Provider.of<AuthProvider>(context, listen: false).setAuthenticated(token);
      Navigator.pushReplacementNamed(context, '/interact');
    } else {
      setState(() {
        _isVerifying = false;
        _hasError = true;
      });
      _shakeController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _shakeController.dispose();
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
        title: Text(
          lang.translate('Secure Authentication', 'सुरक्षित प्रमाणीकरण'),
          style: const TextStyle(color: Colors.white),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_isVerifying)
              Lottie.asset(
                'assets/animations/fingerprint_scan.json',
                width: 250,
                height: 250,
                errorBuilder: (context, error, stackTrace) {
                  return const CircularProgressIndicator(color: Colors.blue);
                },
              )
            else if (_hasError)
              AnimatedBuilder(
                animation: _shakeController,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(0, 0), // Basic fallback for shake in simpler implementation
                    child: const Icon(Icons.error_outline, size: 100, color: Colors.red),
                  );
                },
              )
            else
              const Icon(Icons.fingerprint, size: 150, color: Colors.blue),
              
            const SizedBox(height: 40),
            
            Text(
              _isVerifying 
                  ? lang.translate('Scanning...', 'स्कैन किया जा रहा है...')
                  : _hasError
                      ? lang.translate('Authentication Failed. Try Again.', 'प्रमाणीकरण विफल। पुनः प्रयास करें।')
                      : lang.translate('Place finger on sensor', 'सेंसर पर उंगली रखें'),
              style: const TextStyle(color: Colors.white, fontSize: 24),
            ),
            
            if (_hasError)
              Padding(
                padding: const EdgeInsets.only(top: 20),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFFD700)),
                  onPressed: () {
                    setState(() {
                      _hasError = false;
                    });
                    _startBiometricFlow();
                  },
                  child: Text(
                    lang.translate('Retry', 'पुनः प्रयास करें'), 
                    style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)
                  ),
                ),
              )
          ],
        ),
      ),
    );
  }
}

