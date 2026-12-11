import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

enum FloraButtonVariant { primary, secondary, outlined, text }

class FloraButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final FloraButtonVariant variant;
  final bool isLoading;
  final IconData? icon;
  final double? width;
  const FloraButton({super.key, required this.label, this.onPressed,
      this.variant = FloraButtonVariant.primary, this.isLoading = false,
      this.icon, this.width});

  @override
  Widget build(BuildContext context) {
    Widget child = isLoading
        ? const SizedBox(height: 20, width: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
        : icon != null
            ? Row(mainAxisSize: MainAxisSize.min,
                children: [Icon(icon, size: 18), const SizedBox(width: 8), Text(label)])
            : Text(label);

    Widget button = switch (variant) {
      FloraButtonVariant.primary =>
        ElevatedButton(onPressed: isLoading ? null : onPressed, child: child),
      FloraButtonVariant.secondary =>
        ElevatedButton(onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.secondaryGreen, foregroundColor: AppTheme.primaryGreen),
          child: child),
      FloraButtonVariant.outlined =>
        OutlinedButton(onPressed: isLoading ? null : onPressed, child: child),
      FloraButtonVariant.text =>
        TextButton(onPressed: isLoading ? null : onPressed, child: child),
    };
    return width != null ? SizedBox(width: width, child: button) : button;
  }
}
