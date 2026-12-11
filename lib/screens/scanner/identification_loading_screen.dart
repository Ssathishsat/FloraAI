import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class IdentificationLoadingScreen extends StatefulWidget {
  const IdentificationLoadingScreen({super.key});
  @override State<IdentificationLoadingScreen> createState() => _State();
}

class _State extends State<IdentificationLoadingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _pulse;
  final _steps = const [
    'Analyzing image quality...',
    'Extracting visual features...',
    'Searching plant database...',
    'Retrieving plant information...',
  ];
  int _step = 0;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 1))
      ..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.85, end: 1.1)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
    _cycle();
  }

  void _cycle() async {
    for (var i = 0; i < _steps.length; i++) {
      await Future.delayed(const Duration(milliseconds: 850));
      if (mounted) setState(() => _step = i);
    }
  }

  @override void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      decoration: AppTheme.greenGradientDecoration,
      child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        ScaleTransition(scale: _pulse,
          child: Container(width: 120, height: 120,
            decoration: BoxDecoration(
                color: Colors.white.withAlpha(30), shape: BoxShape.circle),
            child: const Icon(Icons.eco, size: 64, color: Colors.white))),
        const SizedBox(height: 32),
        const Text('Identifying Plant...',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 12),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          child: Text(_steps[_step], key: ValueKey(_step),
              style: const TextStyle(fontSize: 14, color: Colors.white70))),
        const SizedBox(height: 40),
        const SizedBox(width: 160,
          child: LinearProgressIndicator(
            backgroundColor: Colors.white30,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            borderRadius: BorderRadius.all(Radius.circular(4)))),
        const SizedBox(height: 20),
        const Text('This may take a few seconds.',
            style: TextStyle(fontSize: 12, color: Colors.white60)),
      ]))));
}
