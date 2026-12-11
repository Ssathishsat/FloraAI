import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/plant_provider.dart';
import '../../routing/app_router.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final scanCount = ref.watch(scanHistoryProvider).valueOrNull?.length ?? 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile'),
        actions: [IconButton(icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(AppRoutes.settings))]),
      body: SingleChildScrollView(child: Column(children: [
        Container(
          width: double.infinity, padding: const EdgeInsets.all(28),
          decoration: const BoxDecoration(gradient: LinearGradient(
              colors: [AppTheme.primaryGreen, AppTheme.primaryGreenLight],
              begin: Alignment.topLeft, end: Alignment.bottomRight)),
          child: Column(children: [
            CircleAvatar(radius: 44, backgroundColor: Colors.white.withAlpha(50),
              child: Text(user?.name.isNotEmpty == true ? user!.name[0].toUpperCase() : '?',
                  style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.white))),
            const SizedBox(height: 12),
            Text(user?.name ?? 'User',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 4),
            Text(user?.email ?? '', style: const TextStyle(fontSize: 14, color: Colors.white70)),
          ])),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Row(children: [
            _StatCard('$scanCount', 'Plants Scanned', Icons.eco),
            const SizedBox(width: 12),
            const _StatCard('—', 'Conversations', Icons.chat_bubble_outline),
          ])),
        _MenuItem(Icons.history, 'Scan History', () => context.push(AppRoutes.history)),
        _MenuItem(Icons.chat_bubble_outline, 'Chat History', () => context.push(AppRoutes.chatHistory)),
        _MenuItem(Icons.settings_outlined, 'Settings', () => context.push(AppRoutes.settings)),
        _MenuItem(Icons.help_outline, 'About FloraAI', () => _showAbout(context)),
        const Divider(indent: 20, endIndent: 20),
        _MenuItem(Icons.logout, 'Sign Out', () => _confirmLogout(context, ref),
            color: AppTheme.errorColor),
        const SizedBox(height: 40),
      ])));
  }

  void _confirmLogout(BuildContext context, WidgetRef ref) => showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('Sign out?'),
      content: const Text('You will be returned to the login screen.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        TextButton(onPressed: () {
          Navigator.pop(context);
          ref.read(authProvider.notifier).logout().then((_) {
            if (context.mounted) context.go(AppRoutes.login);
          });
        },
            child: const Text('Sign Out', style: TextStyle(color: AppTheme.errorColor))),
      ]));

  void _showAbout(BuildContext context) => showAboutDialog(
    context: context, applicationName: 'FloraAI', applicationVersion: '1.0.0',
    applicationIcon: const Icon(Icons.eco, size: 48, color: AppTheme.primaryGreen),
    children: const [Text(
      'FloraAI is an AI-powered plant identification and knowledge assistant. '
      'It uses machine learning and curated plant databases to help you explore the plant world.\n\n'
      '⚠️ AI identification is not a substitute for expert advice. '
      'Never consume any plant based solely on AI output.')]);
}

class _StatCard extends StatelessWidget {
  final String value, label; final IconData icon;
  const _StatCard(this.value, this.label, this.icon);
  @override
  Widget build(BuildContext context) => Expanded(child: Container(
    padding: const EdgeInsets.all(16), decoration: AppTheme.softCardDecoration,
    child: Row(children: [
      Icon(icon, color: AppTheme.primaryGreen, size: 28), const SizedBox(width: 12),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(value, style: Theme.of(context).textTheme.headlineSmall),
        Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
      ]),
    ])));
}

class _MenuItem extends StatelessWidget {
  final IconData icon; final String label;
  final VoidCallback onTap; final Color? color;
  const _MenuItem(this.icon, this.label, this.onTap, {this.color});
  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: color ?? AppTheme.textPrimary),
    title: Text(label, style: TextStyle(color: color ?? AppTheme.textPrimary)),
    trailing: const Icon(Icons.chevron_right, size: 20),
    onTap: onTap);
}
