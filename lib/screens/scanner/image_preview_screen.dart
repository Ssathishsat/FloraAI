import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/plant_provider.dart';
import '../../routing/app_router.dart';

class ImagePreviewScreen extends ConsumerWidget {
  final String imagePath;
  const ImagePreviewScreen({super.key, required this.imagePath});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black, foregroundColor: Colors.white,
        title: const Text('Preview')),
      body: Column(children: [
        Expanded(child: Center(child: Image.file(File(imagePath), fit: BoxFit.contain))),
        Container(
          color: Colors.black, padding: const EdgeInsets.all(24),
          child: Row(children: [
            Expanded(child: OutlinedButton.icon(
              onPressed: () => context.pop(),
              icon: const Icon(Icons.refresh, color: Colors.white),
              label: const Text('Retake', style: TextStyle(color: Colors.white)),
              style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.white54)))),
            const SizedBox(width: 16),
            Expanded(flex: 2, child: ElevatedButton.icon(
              onPressed: () => _identify(context, ref),
              icon: const Icon(Icons.search),
              label: const Text('Identify Plant'),
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryGreen))),
          ])),
      ]),
    );
  }

  Future<void> _identify(BuildContext context, WidgetRef ref) async {
    context.push(AppRoutes.identificationLoading);
    await ref.read(identificationProvider.notifier).identify(File(imagePath));
    if (context.mounted) {
      context.pop();
      context.push(AppRoutes.identificationResult);
    }
  }
}
