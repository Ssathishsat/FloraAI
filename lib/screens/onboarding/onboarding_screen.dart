import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../routing/app_router.dart';

class _Page { final String title, desc; final IconData icon;
  const _Page(this.title, this.desc, this.icon); }

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pages = const [
    _Page('Identify Any Plant',
        'Point your camera at any plant and FloraAI will identify it — leaves, flowers, fruits and more.',
        Icons.camera_alt),
    _Page('Deep Plant Knowledge',
        'Get scientific names, traditional uses, edibility status, medicinal properties and research references.',
        Icons.menu_book),
    _Page('AI Chatbot Assistant',
        'Ask follow-up questions in English, Tamil, or Hindi. FloraAI answers from verified plant knowledge.',
        Icons.chat_bubble_outline),
    _Page('Stay Safe',
        'FloraAI clearly flags toxic plants and uncertain identifications. Never consume a plant based on AI alone.',
        Icons.shield_outlined),
  ];
  int _cur = 0;
  final _ctrl = PageController();

  Future<void> _finish() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(AppConstants.onboardingKey, true);
    if (mounted) context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _cur == _pages.length - 1;
    return Scaffold(
      body: SafeArea(child: Column(children: [
        Expanded(child: PageView.builder(
          controller: _ctrl, itemCount: _pages.length,
          onPageChanged: (i) => setState(() => _cur = i),
          itemBuilder: (_, i) => Padding(
            padding: const EdgeInsets.all(32),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Container(width: 140, height: 140,
                  decoration: const BoxDecoration(color: AppTheme.accentGreen, shape: BoxShape.circle),
                  child: Icon(_pages[i].icon, size: 72, color: AppTheme.primaryGreen)),
              const SizedBox(height: 40),
              Text(_pages[i].title, style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              Text(_pages[i].desc, style: Theme.of(context).textTheme.bodyLarge
                  ?.copyWith(color: AppTheme.textSecondary), textAlign: TextAlign.center),
            ])))),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_pages.length, (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: i == _cur ? 24 : 8, height: 8,
                  decoration: BoxDecoration(
                      color: i == _cur ? AppTheme.primaryGreen : AppTheme.accentGreen,
                      borderRadius: BorderRadius.circular(4))))),
            const SizedBox(height: 24),
            SizedBox(width: double.infinity,
                child: ElevatedButton(
                    onPressed: isLast ? _finish : () => _ctrl.nextPage(
                        duration: const Duration(milliseconds: 300), curve: Curves.easeInOut),
                    child: Text(isLast ? 'Get Started' : 'Next'))),
            if (!isLast) TextButton(onPressed: _finish, child: const Text('Skip')),
          ])),
      ])));
  }
}
