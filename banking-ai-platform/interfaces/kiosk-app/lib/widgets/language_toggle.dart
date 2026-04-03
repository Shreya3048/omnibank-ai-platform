import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';

class LanguageToggle extends StatelessWidget {
  const LanguageToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageProvider>(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'EN',
          style: TextStyle(
            color: lang.currentLanguage == 'en' ? Colors.white : Colors.white70,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        Switch(
          value: lang.currentLanguage == 'hi',
          onChanged: (val) => lang.toggleLanguage(),
          activeColor: const Color(0xFFFFD700),
          inactiveThumbColor: Colors.white,
          inactiveTrackColor: Colors.white24,
        ),
        Text(
          'हिं',
          style: TextStyle(
            color: lang.currentLanguage == 'hi' ? Colors.white : Colors.white70,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ],
    );
  }
}

