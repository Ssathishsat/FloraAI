import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/plant_provider.dart';
import '../../routing/app_router.dart';
import '../../widgets/common/confidence_badge.dart';
import '../../widgets/common/error_view.dart';

class IdentificationResultScreen extends ConsumerWidget {
  const IdentificationResultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(identificationProvider);

    if (state.status == IdentificationStatus.error) {
      return Scaffold(
        appBar: AppBar(title: const Text('Identification Failed')),
        body: ErrorView(
          message: state.errorMessage ?? 'Could not identify the plant.',
          onRetry: () { ref.read(identificationProvider.notifier).reset(); context.go(AppRoutes.scanner); }));
    }

    final result = state.result;
    if (result == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('No Result')),
        body: ErrorView(message: 'No identification result found.',
            onRetry: () => context.go(AppRoutes.scanner)));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Identification Result'),
        actions: [
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline), tooltip: 'Ask FloraAI',
            onPressed: () => context.push(AppRoutes.chatbot,
                extra: result.candidates.firstOrNull?.scientificName)),
        ]),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (state.pendingImage != null)
            ClipRRect(borderRadius: BorderRadius.circular(16),
              child: Image.file(state.pendingImage!, height: 220,
                  width: double.infinity, fit: BoxFit.cover)),
          const SizedBox(height: 20),

          if (!result.isConfident || result.needsBetterImage)
            Container(
              padding: const EdgeInsets.all(14),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: AppTheme.cautionColor.withAlpha(20),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.cautionColor)),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.info_outline, color: AppTheme.cautionColor, size: 18),
                const SizedBox(width: 10),
                Expanded(child: Text(
                  result.needsBetterImage
                      ? 'The image quality is insufficient for confident identification. Please try a clearer photo showing leaves, flowers, or fruit.'
                      : 'Confidence is low. The results below are ranked candidates — please verify before relying on this identification.',
                  style: const TextStyle(fontSize: 13, color: AppTheme.warningColor))),
              ])),

          if (result.needsBetterImage) ...[
            SizedBox(width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => context.go(AppRoutes.scanner),
                icon: const Icon(Icons.camera_alt), label: const Text('Take Another Photo'))),
            const SizedBox(height: 24),
          ],

          Text('Possible Matches', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 12),

          ...result.candidates.asMap().entries.map((entry) {
            final i = entry.key; final c = entry.value;
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: i == 0 && result.isConfident
                  ? BoxDecoration(borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.primaryGreen, width: 2))
                  : AppTheme.cardDecoration,
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: CircleAvatar(backgroundColor: AppTheme.accentGreen,
                  child: Text('${i + 1}', style: const TextStyle(
                      color: AppTheme.primaryGreen, fontWeight: FontWeight.bold))),
                title: Row(children: [
                  Expanded(child: Text(c.commonName,
                      style: Theme.of(context).textTheme.titleMedium)),
                  ConfidenceBadge(score: c.score),
                ]),
                subtitle: Padding(padding: const EdgeInsets.only(top: 4),
                  child: Text(c.scientificName,
                      style: const TextStyle(fontStyle: FontStyle.italic))),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/plant/${c.scientificName}'),
              ));
          }),

          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppTheme.cardBackground,
                borderRadius: BorderRadius.circular(12)),
            child: const Text(
              '⚠️ This identification is for educational purposes only. Never consume any plant based solely on AI output. Always consult a qualified botanist or expert.',
              style: TextStyle(fontSize: 12, color: AppTheme.textSecondary))),
        ])));
  }
}
