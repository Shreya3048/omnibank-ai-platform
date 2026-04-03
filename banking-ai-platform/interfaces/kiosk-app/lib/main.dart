
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/splash_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/interaction_screen.dart';
import 'providers/language_provider.dart';
import 'providers/auth_provider.dart';

import 'screens/otp_screen.dart';
import 'screens/biometric_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: const KioskApp(),
    ),
  );
}

class KioskApp extends StatelessWidget {
  const KioskApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OmniBank | Swara AI Kiosk',
      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.blue,
        fontFamily: 'Inter',
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/auth': (context) => const AuthScreen(),
        '/interact': (context) => const InteractionScreen(),
        '/otp': (context) => const OtpScreen(),
        '/biometric': (context) => const BiometricScreen(),
      },
      debugShowCheckedModeBanner: false,
    );
  }
}

