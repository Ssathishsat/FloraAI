import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/plant_provider.dart';
import '../../routing/app_router.dart';
import '../../widgets/common/section_header.dart';
import '../../widgets/plant/plant_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final historyAsync = ref.watch(scanHistoryProvider);

    return Scaffold(
      backgroundColor: AppTheme.backgroundWhite,
      body: SafeArea(
        child: CustomScrollView(slivers: [
          SliverAppBar(
            floating: true,
            backgroundColor: AppTheme.surfaceWhite,
            elevation: 0,
            title: Row(children: [
              const Icon(Icons.eco, color: AppTheme.primaryGreen),
              const SizedBox(width: 8),
              Text('FloraAI', style: Theme.of(context).textTheme.headlineSmall),
            ]),
            actions: [
              IconButton(icon: const Icon(Icons.search), onPressed: () {}),
              IconButton(
                  icon: const Icon(Icons.person_outline),
                  onPressed: () => context.push(AppRoutes.profile)),
            ],
          ),
          SliverToBoxAdapter(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _HeroBanner(userName: user?.name.split(' ').first ?? 'Explorer'),
              const SizedBox(height: 8),
              _QuickActions(),
              const SizedBox(height: 8),
              const SectionHeader(title: 'Plant Categories'),
              _CategoriesRow(),
              const SizedBox(height: 8),
              SectionHeader(
                title: 'Recent Scans',
                actionLabel: 'See All',
                onAction: () => context.push(AppRoutes.history),
              ),
            ]),
          ),
          historyAsync.when(
            loading: () => const SliverToBoxAdapter(
                child: Center(child: Padding(padding: EdgeInsets.all(32),
                    child: CircularProgressIndicator()))),
            error: (_, __) => const SliverToBoxAdapter(child: SizedBox()),
            data: (items) {
              final recent = items.take(6).toList();
              if (recent.isEmpty) {
                return SliverToBoxAdapter(child: _EmptyScansHint());
              }
              return SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverGrid.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.8,
                  children: recent.map((item) => PlantCard(
                    item: item,
                    onTap: () => context.push(
                        '/plant/${item.topCandidate?.scientificName ?? item.scanId}'),
                  )).toList(),
                ),
              );
            },
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ]),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.scanner),
        icon: const Icon(Icons.camera_alt),
        label: const Text('Scan Plant'),
        backgroundColor: AppTheme.primaryGreen,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      bottomNavigationBar: const _BottomNav(currentIndex: 0),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  final String userName;
  const _HeroBanner({required this.userName});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.all(20),
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
          colors: [AppTheme.primaryGreen, AppTheme.primaryGreenLight],
          begin: Alignment.topLeft, end: Alignment.bottomRight),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Hello, $userName! 👋',
            style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        const Text('Discover the plant world around you.',
            style: TextStyle(color: Colors.white70, fontSize: 13)),
      ])),
      const Icon(Icons.eco, size: 56, color: Colors.white30),
    ]),
  );
}

class _QuickActions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final actions = [
      (Icons.camera_alt, 'Scan', AppRoutes.scanner),
      (Icons.chat_bubble_outline, 'Chat', AppRoutes.chatbot),
      (Icons.history, 'History', AppRoutes.history),
      (Icons.settings, 'Settings', AppRoutes.settings),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: actions.map((a) => GestureDetector(
          onTap: () => context.push(a.$3),
          child: Column(children: [
            Container(width: 60, height: 60,
              decoration: BoxDecoration(
                  color: AppTheme.accentGreen, borderRadius: BorderRadius.circular(16)),
              child: Icon(a.$1, color: AppTheme.primaryGreen, size: 28)),
            const SizedBox(height: 6),
            Text(a.$2, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
          ]),
        )).toList(),
      ),
    );
  }
}

class _CategoriesRow extends StatelessWidget {
  static const _cats = [
    ('🌿', 'Herbs'), ('🌳', 'Trees'), ('🌸', 'Flowers'),
    ('🍄', 'Fungi'), ('🌵', 'Succulents'), ('🌾', 'Crops'),
  ];
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 90,
    child: ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: _cats.length,
      itemBuilder: (_, i) => Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: AppTheme.surfaceWhite, borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.accentGreen)),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(_cats[i].$1, style: const TextStyle(fontSize: 24)),
          const SizedBox(height: 4),
          Text(_cats[i].$2, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
        ]),
      ),
    ),
  );
}

class _EmptyScansHint extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(32),
    child: Column(children: [
      const Icon(Icons.eco_outlined, size: 64, color: AppTheme.accentGreen),
      const SizedBox(height: 12),
      Text('No scans yet', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      const Text('Tap the Scan Plant button to identify your first plant!',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
    ]),
  );
}

class _BottomNav extends StatelessWidget {
  final int currentIndex;
  const _BottomNav({required this.currentIndex});
  @override
  Widget build(BuildContext context) => BottomNavigationBar(
    currentIndex: currentIndex,
    onTap: (i) {
      const routes = [AppRoutes.home, AppRoutes.chatbot, AppRoutes.history, AppRoutes.profile];
      context.go(routes[i]);
    },
    items: const [
      BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Home'),
      BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline), label: 'Chat'),
      BottomNavigationBarItem(icon: Icon(Icons.history), label: 'History'),
      BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
    ],
  );
}
