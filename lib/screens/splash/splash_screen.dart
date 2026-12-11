import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/auth_provider.dart';
import '../../routing/app_router.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});
  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade, _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _fade = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeIn));
    _scale = Tween<double>(begin: 0.7, end: 1)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut));
    _ctrl.forward();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    final prefs = await SharedPreferences.getInstance();
    final onboarded = prefs.getBool(AppConstants.onboardingKey) ?? false;
    if (!onboarded) {
      if (mounted) context.go(AppRoutes.onboarding);
      return;
    }
    // Wait until the auth check resolves (max ~10s)
    for (var i = 0; i < 20; i++) {
      final status = ref.read(authProvider).status;
      if (status == AuthStatus.authenticated) {
        if (mounted) context.go(AppRoutes.home);
        return;
      }
      if (status == AuthStatus.unauthenticated) {
        if (mounted) context.go(AppRoutes.login);
        return;
      }
      await Future.delayed(const Duration(milliseconds: 500));
    }
    // Timeout – fall back to login
    if (mounted) context.go(AppRoutes.login);
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: AppTheme.greenGradientDecoration,
        child: Center(
          child: FadeTransition(
            opacity: _fade,
            child: ScaleTransition(
              scale: _scale,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  width: 100, height: 100,
                  decoration: BoxDecoration(color: Colors.white.withAlpha(30), shape: BoxShape.circle),
                  child: const Icon(Icons.eco, size: 60, color: Colors.white)),
                const SizedBox(height: 20),
                const Text('FloraAI',
                    style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold,
                        color: Colors.white, letterSpacing: 2)),
                const SizedBox(height: 8),
                Text('Your Intelligent Plant Assistant',
                    style: TextStyle(fontSize: 14, color: Colors.white.withAlpha(200))),
                const SizedBox(height: 48),
                const SizedBox(width: 32, height: 32,
                    child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white), strokeWidth: 2)),
              ]))))));
  }
}
