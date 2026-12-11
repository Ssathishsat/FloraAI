import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class FloraTextField extends StatelessWidget {
  final String label;
  final String? hint;
  final TextEditingController? controller;
  final bool obscureText;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final int? maxLines;
  final void Function(String)? onChanged;
  final bool readOnly;
  final VoidCallback? onTap;
  const FloraTextField({super.key, required this.label, this.hint, this.controller,
      this.obscureText = false, this.keyboardType = TextInputType.text,
      this.validator, this.suffixIcon, this.prefixIcon, this.maxLines = 1,
      this.onChanged, this.readOnly = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: Theme.of(context).textTheme.titleMedium
          ?.copyWith(fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
      const SizedBox(height: 6),
      TextFormField(
        controller: controller, obscureText: obscureText,
        keyboardType: keyboardType, validator: validator,
        maxLines: maxLines, onChanged: onChanged, readOnly: readOnly, onTap: onTap,
        decoration: InputDecoration(
          hintText: hint, suffixIcon: suffixIcon, prefixIcon: prefixIcon)),
    ]);
  }
}
