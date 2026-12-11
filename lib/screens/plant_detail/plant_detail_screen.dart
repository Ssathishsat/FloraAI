import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/plant_provider.dart';
import '../../routing/app_router.dart';
import '../../widgets/common/error_view.dart';
import '../../widgets/plant/edibility_badge.dart';

class PlantDetailScreen extends ConsumerWidget {
  final String plantId;
  const PlantDetailScreen({super.key, required this.plantId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(plantDetailProvider(plantId));
    return async.when(
      loading: () => Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: ErrorView(message: e.toString(),
            onRetry: () => ref.refresh(plantDetailProvider(plantId)))),
      data: (plant) => Scaffold(
        body: CustomScrollView(slivers: [
          SliverAppBar(
            expandedHeight: 260, pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: plant.imageUrl != null
                  ? CachedNetworkImage(imageUrl: plant.imageUrl!, fit: BoxFit.cover,
                      placeholder: (_, __) => Container(color: AppTheme.accentGreen))
                  : Container(color: AppTheme.accentGreen,
                      child: const Icon(Icons.eco, size: 80, color: AppTheme.primaryGreen))),
            actions: [
              IconButton(icon: const Icon(Icons.chat_bubble_outline, color: Colors.white),
                tooltip: 'Ask FloraAI',
                onPressed: () => context.push(AppRoutes.chatbot, extra: plant.plantId)),
            ]),
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(delegate: SliverChildListDelegate([
              Text(plant.commonName, style: Theme.of(context).textTheme.headlineLarge),
              const SizedBox(height: 4),
              Text(plant.scientificName,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontStyle: FontStyle.italic, color: AppTheme.textSecondary)),
              if (plant.family != null) ...[
                const SizedBox(height: 4),
                Text('Family: ${plant.family}', style: Theme.of(context).textTheme.bodySmall),
              ],
              if (plant.category != null) ...[const SizedBox(height: 8), Chip(label: Text(plant.category!))],
              const SizedBox(height: 16),
              if (plant.edibility != null) ...[EdibilityBadge(status: plant.edibility!.status), const SizedBox(height: 16)],
              if (plant.description != null) ...[_STitle('About'), Text(plant.description!), const SizedBox(height: 20)],
              if (plant.physicalCharacteristics.isNotEmpty) ...[_STitle('Physical Characteristics'), _Bullets(plant.physicalCharacteristics), const SizedBox(height: 20)],
              if (plant.habitatDistribution.isNotEmpty) ...[_STitle('Habitat & Distribution'), _Bullets(plant.habitatDistribution), const SizedBox(height: 20)],
              if (plant.foodAndCulinaryUses.isNotEmpty) ...[_STitle('Food & Culinary Uses'), _Bullets(plant.foodAndCulinaryUses), const SizedBox(height: 20)],
              if (plant.traditionalUses.isNotEmpty) ...[_STitle('Traditional Uses'), _Bullets(plant.traditionalUses), const SizedBox(height: 20)],
              if (plant.traditionalMedicinalUses.isNotEmpty) ...[
                _STitle('Traditional Medicinal Uses'),
                _DisclaimerBox('Traditional uses are not clinical evidence. Consult a healthcare professional before use.'),
                const SizedBox(height: 8), _Bullets(plant.traditionalMedicinalUses), const SizedBox(height: 20),
              ],
              if (plant.scientificallySupportedProperties.isNotEmpty) ...[
                _STitle('Scientifically Studied Properties'),
                _Bullets(plant.scientificallySupportedProperties),
                if (plant.evidenceLimitations != null) ...[const SizedBox(height: 8), _DisclaimerBox(plant.evidenceLimitations!)],
                const SizedBox(height: 20),
              ],
              if (plant.agriculturalUses.isNotEmpty) ...[_STitle('Agricultural Uses'), _Bullets(plant.agriculturalUses), const SizedBox(height: 20)],
              if (plant.commercialIndustrialUses.isNotEmpty) ...[_STitle('Commercial & Industrial Uses'), _Bullets(plant.commercialIndustrialUses), const SizedBox(height: 20)],
              if (plant.edibility != null && plant.edibility!.edibleParts.isNotEmpty) ...[
                _STitle('Edible Parts'), _Bullets(plant.edibility!.edibleParts),
                if (plant.edibility!.preparationRequirements.isNotEmpty) ...[const SizedBox(height: 8), _STitle('Preparation'), _Bullets(plant.edibility!.preparationRequirements)],
                if (plant.edibility!.allergyWarnings.isNotEmpty) ...[const SizedBox(height: 8), _DisclaimerBox('Allergy warnings: ${plant.edibility!.allergyWarnings.join("; ")}')],
                const SizedBox(height: 20),
              ],
              if (plant.toxicityWarnings.isNotEmpty) ...[_STitle('Toxicity & Safety'), _Bullets(plant.toxicityWarnings, warn: true), const SizedBox(height: 20)],
              if (plant.safetyPrecautions.isNotEmpty) ...[_STitle('Safety Precautions'), _Bullets(plant.safetyPrecautions), const SizedBox(height: 20)],
              if (plant.researchReferences.isNotEmpty) ...[
                _STitle('Research References'),
                ...plant.researchReferences.map((r) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: AppTheme.cardBackground, borderRadius: BorderRadius.circular(10)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(r.title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    if (r.authors != null) Text(r.authors!, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                    if (r.year != null) Text(r.year!, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                  ]))),
                const SizedBox(height: 20),
              ],
              _DisclaimerBox('⚠️ This information is for educational purposes only. Never consume any plant solely based on AI identification. For health decisions, always consult a qualified professional.'),
              const SizedBox(height: 40),
            ])))]),
      ));
  }
}

class _STitle extends StatelessWidget {
  final String t; const _STitle(this.t);
  @override Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(t, style: Theme.of(context).textTheme.titleLarge));
}

class _Bullets extends StatelessWidget {
  final List<String> items; final bool warn;
  const _Bullets(this.items, {this.warn = false});
  @override Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: items.map((item) => Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(warn ? Icons.warning_amber : Icons.circle,
            size: warn ? 16 : 8, color: warn ? AppTheme.dangerColor : AppTheme.primaryGreen),
        const SizedBox(width: 10),
        Expanded(child: Text(item, style: const TextStyle(fontSize: 14))),
      ]))).toList());
}

class _DisclaimerBox extends StatelessWidget {
  final String text; const _DisclaimerBox(this.text);
  @override Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppTheme.warningColor.withAlpha(15),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: AppTheme.warningColor.withAlpha(80))),
    child: Text(text, style: const TextStyle(fontSize: 12, color: AppTheme.warningColor)));
}
