import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_gate.dart';
import 'onboarding_page.dart';

/// Animated splash screen (2.5 second), phir onboarding (sirf pehli baar) ya AuthGate.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});
  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..forward();

  @override
  void initState() {
    super.initState();
    _next();
  }

  Future<void> _next() async {
    var seen = false;
    try {
      final prefs = await SharedPreferences.getInstance();
      seen = prefs.getBool('seen_onboarding') ?? false;
    } catch (_) {}
    await Future.delayed(const Duration(milliseconds: 2500));
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, __, ___) =>
            seen ? const AuthGate() : const OnboardingPage(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF3E3),
      body: Center(
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, __) {
            final pop = Curves.elasticOut.transform(_c.value.clamp(0.0, 1.0));
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Transform.scale(
                  scale: pop,
                  child: Image.asset('assets/images/logo_tile.png', width: 240),
                ),
                const SizedBox(height: 18),
                Opacity(
                  opacity: _c.value,
                  child: Image.asset('assets/images/tagline.png', width: 230),
                ),
                const SizedBox(height: 28),
                const SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(strokeWidth: 3),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
