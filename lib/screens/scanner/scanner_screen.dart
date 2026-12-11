import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme/app_theme.dart';
import '../../routing/app_router.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});
  @override State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  final _picker = ImagePicker();
  bool _picking = false;

  Future<void> _pick(ImageSource source) async {
    if (_picking) return;
    setState(() => _picking = true);
    try {
      final xfile = await _picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1600,
        maxHeight: 1600,
        requestFullMetadata: false,
      );
      if (xfile != null && mounted) {
        context.push(AppRoutes.imagePreview, extra: xfile.path);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not access camera or gallery: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _picking = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan a Plant')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.cardBackground, borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.accentGreen)),
            child: const Row(children: [
              Icon(Icons.tips_and_updates_outlined, color: AppTheme.primaryGreen),
              SizedBox(width: 12),
              Expanded(child: Text(
                'For best results, include the whole plant with leaves, flowers, or fruit visible in good lighting.',
                style: TextStyle(fontSize: 13))),
            ])),
          const SizedBox(height: 40),
          Container(width: 180, height: 180,
            decoration: const BoxDecoration(color: AppTheme.accentGreen, shape: BoxShape.circle),
            child: const Icon(Icons.eco, size: 90, color: AppTheme.primaryGreen)),
          const SizedBox(height: 40),
          SizedBox(width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _picking ? null : () => _pick(ImageSource.camera),
              icon: const Icon(Icons.camera_alt), label: const Text('Take Photo'))),
          const SizedBox(height: 16),
          SizedBox(width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _picking ? null : () => _pick(ImageSource.gallery),
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('Choose from Gallery'))),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.warningColor.withAlpha(15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.warningColor.withAlpha(80))),
            child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.warning_amber_rounded, color: AppTheme.warningColor, size: 18),
              SizedBox(width: 10),
              Expanded(child: Text(
                'Never consume a plant based solely on an AI identification. Always verify with a qualified expert.',
                style: TextStyle(fontSize: 12, color: AppTheme.warningColor))),
            ])),
        ]),
      ),
    );
  }
}
