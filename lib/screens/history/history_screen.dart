import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/plant_provider.dart';
import '../../widgets/plant/plant_card.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(scanHistoryProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Plant History'),
        actions: [
          historyAsync.whenOrNull(data: (items) => items.isNotEmpty
              ? TextButton(
                  onPressed: () => _confirmClearAll(context, ref),
                  child: const Text('Clear All', style: TextStyle(color: AppTheme.errorColor)))
              : null) ?? const SizedBox(),
        ]),
      body: historyAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.error_outline, size: 48, color: AppTheme.textHint),
          const SizedBox(height: 12),
          Text(e.toString(), textAlign: TextAlign.center),
          const SizedBox(height: 16),
          OutlinedButton(
              onPressed: () => ref.read(scanHistoryProvider.notifier).load(),
              child: const Text('Retry')),
        ])),
        data: (items) {
          if (items.isEmpty) {
            return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.eco_outlined, size: 72, color: AppTheme.accentGreen),
              const SizedBox(height: 16),
              Text('No plants scanned yet', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              const Text('Scan a plant to see it here.',
                  style: TextStyle(color: AppTheme.textSecondary)),
            ]));
          }
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 0.78),
            itemCount: items.length,
            itemBuilder: (_, i) {
              final item = items[i];
              return Dismissible(
                key: Key(item.scanId),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 16),
                  decoration: BoxDecoration(color: AppTheme.errorColor, borderRadius: BorderRadius.circular(16)),
                  child: const Icon(Icons.delete_outline, color: Colors.white)),
                confirmDismiss: (_) => _confirmDelete(context),
                onDismissed: (_) => ref.read(scanHistoryProvider.notifier).delete(item.scanId),
                child: PlantCard(item: item,
                    onTap: () => context.push('/plant/${item.topCandidate?.scientificName ?? item.scanId}')));
            });
        }));
  }

  Future<bool> _confirmDelete(BuildContext context) async => await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('Delete scan?'),
      content: const Text('This will permanently remove this plant scan.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
        TextButton(onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: AppTheme.errorColor))),
      ])) ?? false;

  void _confirmClearAll(BuildContext context, WidgetRef ref) => showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('Clear all history?'),
      content: const Text('This will permanently delete all your plant scan history.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        TextButton(onPressed: () => Navigator.pop(context),
            child: const Text('Clear All', style: TextStyle(color: AppTheme.errorColor))),
      ]));
}
