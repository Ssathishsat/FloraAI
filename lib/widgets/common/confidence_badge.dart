import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class ConfidenceBadge extends StatelessWidget {
  final double? score;
  const ConfidenceBadge({super.key, this.score});

  @override
  Widget build(BuildContext context) {
    if (score == null) return _Chip(label: 'Score unavailable', color: AppTheme.unknownColor);
    final pct = (score! * 100).round();
    final color = pct >= 75 ? AppTheme.safeColor : pct >= 45 ? AppTheme.cautionColor : AppTheme.dangerColor;
    return _Chip(label: '$pct% match', color: color);
  }
}

class _Chip extends StatelessWidget {
  final String label; final Color color;
  const _Chip({required this.label, required this.color});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(25), borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color, width: 1)),
      child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)));
  }
}
