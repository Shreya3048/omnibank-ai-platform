import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _floatController;
  late Animation<Offset> _floatAnimation;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  
  late Timer _timeTimer;
  String _currentTime = "";
  
  // Particles
  final Random _random = Random();
  final List<Particle> _particles = [];
  late AnimationController _particleController;

  @override
  void initState() {
    super.initState();
    _updateTime();
    _timeTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateTime();
    });

    _floatController = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat(reverse: true);
    _floatAnimation = Tween<Offset>(begin: const Offset(0, -0.03), end: const Offset(0, 0.03)).animate(CurvedAnimation(parent: _floatController, curve: Curves.easeInOut));

    _pulseController = AnimationController(vsync: this, duration: const Duration(seconds: 1))..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut));

    _particleController = AnimationController(vsync: this, duration: const Duration(seconds: 10))..repeat();
    _particleController.addListener(() {
      _updateParticles();
      if (mounted) setState(() {});
    });

    for (int i = 0; i < 40; i++) {
      _particles.add(Particle(
        x: _random.nextDouble(),
        y: _random.nextDouble(),
        speedY: _random.nextDouble() * 0.002 + 0.001,
        speedX: (_random.nextDouble() - 0.5) * 0.002,
        size: _random.nextDouble() * 3 + 1,
        opacity: _random.nextDouble() * 0.5 + 0.1,
      ));
    }
  }

  void _updateTime() {
    if (mounted) {
      setState(() {
        _currentTime = DateFormat('hh:mm:ss a').format(DateTime.now());
      });
    }
  }

  void _updateParticles() {
    for (var p in _particles) {
      p.y -= p.speedY;
      p.x += p.speedX;
      if (p.y < 0) {
        p.y = 1.0;
        p.x = _random.nextDouble();
      }
      if (p.x < 0) p.x = 1.0;
      if (p.x > 1) p.x = 0.0;
    }
  }

  @override
  void dispose() {
    _timeTimer.cancel();
    _floatController.dispose();
    _pulseController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageProvider>(context);

    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.pushReplacementNamed(context, '/auth'),
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            )
          ),
          child: Stack(
            children: [
              // Particle Layer
              CustomPaint(
                painter: ParticlePainter(_particles),
                size: Size.infinite,
              ),

              // Language Toggle
              Positioned(
                top: 40,
                right: 40,
                child: Row(
                  children: [
                    Text('EN', style: TextStyle(color: lang.currentLanguage == 'en' ? Colors.white : Colors.white70, fontWeight: FontWeight.bold, fontSize: 18)),
                    Switch(
                      value: lang.currentLanguage == 'hi',
                      onChanged: (val) => lang.toggleLanguage(),
                      activeColor: const Color(0xFFFFD700),
                    ),
                    Text('हिं', style: TextStyle(color: lang.currentLanguage == 'hi' ? Colors.white : Colors.white70, fontWeight: FontWeight.bold, fontSize: 18)),
                  ],
                ),
              ),

              // Main Content
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Floating Logo
                    SlideTransition(
                      position: _floatAnimation,
                      child: Container(
                        width: 160,
                        height: 160,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF4A90D9).withOpacity(0.4),
                              blurRadius: 30,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        child: Image.asset(
                          'assets/images/swara_logo.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'OmniBank AI Workspace',
                      style: TextStyle(fontSize: 32, color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Powered by Swara AI',
                      style: TextStyle(fontSize: 16, color: Color(0xFFFFD700), fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 80),

                    // Pulsing CTA
                    AnimatedBuilder(
                      animation: _pulseAnimation,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: _pulseAnimation.value,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: const Color(0xFFFFD700).withOpacity((_pulseAnimation.value - 1) * 20), // alpha fades
                                width: 2,
                              )
                            ),
                            child: Text(
                              lang.translate('Tap the Screen to Begin', 'शुरू करने के लिए स्क्रीन टैप करें'),
                              style: const TextStyle(fontSize: 24, color: Colors.white),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              // Bottom Bar
              Positioned(
                bottom: 20,
                left: 20,
                right: 20,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.wifi, color: Colors.greenAccent, size: 20),
                        const SizedBox(width: 8),
                        Text('Main Branch', style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 16)),
                      ],
                    ),
                    Text(_currentTime, style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 16)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class Particle {
  double x, y;
  double speedY, speedX;
  double size, opacity;
  Particle({required this.x, required this.y, required this.speedY, required this.speedX, required this.size, required this.opacity});
}

class ParticlePainter extends CustomPainter {
  final List<Particle> particles;
  ParticlePainter(this.particles);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width == 0 || size.height == 0) return;
    for (var p in particles) {
      final paint = Paint()
        ..color = Colors.white.withOpacity(p.opacity)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(p.x * size.width, p.y * size.height), p.size, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

