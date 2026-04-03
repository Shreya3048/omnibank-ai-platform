import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../providers/language_provider.dart';
import '../widgets/auth_option_card.dart';

class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});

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
          onPressed: () => Navigator.pushReplacementNamed(context, '/'),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(
                'assets/images/omnibank_logo.svg',
                width: 60,
                height: 60,
              ),
              const SizedBox(height: 20),
              Text(
                lang.translate('Secure Authentication', 'सुरक्षित प्रमाणीकरण'),
                style: const TextStyle(fontSize: 28, color: Colors.white, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 40),
              
              // Card Number Input
              SizedBox(
                width: 400,
                child: TextField(
                  style: const TextStyle(color: Colors.white, fontSize: 18, letterSpacing: 2),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.credit_card, color: Colors.white70),
                    hintText: 'XXXX XXXX XXXX XXXX',
                    hintStyle: const TextStyle(color: Colors.white30),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.1),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  maxLength: 19,
                ),
              ),
              
              const SizedBox(height: 30),
              
              // OR Divider
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(height: 1, width: 100, color: Colors.white24),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 15),
                    child: Text('OR', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
                  ),
                  Container(height: 1, width: 100, color: Colors.white24),
                ],
              ),
              
              const SizedBox(height: 40),
              
              // Option Cards
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AuthOptionCard(
                    title: lang.translate('Biometric Authentication', 'बायोमेट्रिक प्रमाणीकरण'),
                    subtitle: lang.translate('Use fingerprint or face ID', 'फिंगरप्रिंट या फेस आईडी का उपयोग करें'),
                    iconContent: const Icon(Icons.fingerprint, size: 80, color: Colors.blueAccent),
                    onTap: () => Navigator.pushNamed(context, '/biometric'),
                  ),
                  const SizedBox(width: 40),
                  AuthOptionCard(
                    title: lang.translate('OTP Authentication', 'OTP प्रमाणीकरण'),
                    subtitle: lang.translate('Receive code on registered mobile', 'पंजीकृत मोबाइल पर कोड प्राप्त करें'),
                    iconContent: const Icon(Icons.phone_android, size: 80, color: Color(0xFFFFD700)),
                    onTap: () => Navigator.pushNamed(context, '/otp'),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}

