import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/theme/app_theme.dart';
import '../../models/scan_history_model.dart';

class PlantCard extends StatelessWidget {
  final ScanHistoryItem item;
  final VoidCallback? onTap;
  const PlantCard({super.key, required this.item, this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = item.topCandidate;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: AppTheme.cardDecoration,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: AspectRatio(aspectRatio: 4 / 3,
              child: item.imageUrl != null
                  ? CachedNetworkImage(imageUrl: item.imageUrl!, fit: BoxFit.cover,
                      placeholder: (_, __) => Container(color: AppTheme.accentGreen),
                      errorWidget: (_, __, ___) => _Placeholder())
                  : _Placeholder())),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(c?.commonName ?? 'Unknown Plant',
                  style: Theme.of(context).textTheme.titleMedium,
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Text(c?.scientificName ?? '',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              if (!item.isConfident) ...[
                const SizedBox(height: 4),
                Row(children: [
                  Icon(Icons.info_outline, size: 12, color: AppTheme.cautionColor),
                  const SizedBox(width: 4),
                  Text('Low confidence', style: TextStyle(fontSize: 10, color: AppTheme.cautionColor)),
                ]),
              ],
            ])),
        ])));
  }
}

class _Placeholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    color: AppTheme.accentGreen,
    child: const Center(child: Icon(Icons.eco, size: 48, color: AppTheme.primaryGreen)));
}
