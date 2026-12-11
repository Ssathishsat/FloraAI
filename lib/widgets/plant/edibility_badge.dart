import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/plant_detail_model.dart';

class EdibilityBadge extends StatelessWidget {
  final EdibilityStatus status;
  const EdibilityBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, color, icon) = switch (status) {
      EdibilityStatus.edible => ('Edible', AppTheme.safeColor, Icons.check_circle),
      EdibilityStatus.inedible => ('Not Edible', AppTheme.cautionColor, Icons.cancel),
      EdibilityStatus.toxic => ('Toxic', AppTheme.dangerColor, Icons.warning_amber),
      EdibilityStatus.partsEdible => ('Some Parts Edible', AppTheme.cautionColor, Icons.info),
      EdibilityStatus.unknown => ('Edibility Unknown', AppTheme.unknownColor, Icons.help_outline),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: color.withAlpha(20),
          borderRadius: BorderRadius.circular(20), border: Border.all(color: color)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 16, color: color), const SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color)),
      ]));
  }
}
