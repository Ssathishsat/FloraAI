import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/chat_provider.dart';
import '../../routing/app_router.dart';

class ChatHistoryScreen extends ConsumerWidget {
  const ChatHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(chatHistoryProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Chat History')),
      body: historyAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (conversations) {
          if (conversations.isEmpty) {
            return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.chat_bubble_outline, size: 64, color: AppTheme.accentGreen),
              const SizedBox(height: 16),
              Text('No conversations yet', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              TextButton(onPressed: () => context.push(AppRoutes.chatbot),
                  child: const Text('Start a conversation')),
            ]));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: conversations.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) {
              final c = conversations[i];
              final lastMsg = c.messages.isNotEmpty ? c.messages.last : null;
              return Container(
                decoration: AppTheme.cardDecoration,
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: const CircleAvatar(backgroundColor: AppTheme.accentGreen,
                      child: Icon(Icons.eco, color: AppTheme.primaryGreen)),
                  title: Text(c.title ?? c.plantId ?? 'General conversation',
                      style: Theme.of(context).textTheme.titleMedium),
                  subtitle: lastMsg?.text != null
                      ? Text(lastMsg!.text!, maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12)) : null,
                  trailing: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(_fmt(c.updatedAt ?? c.createdAt),
                        style: const TextStyle(fontSize: 10, color: AppTheme.textHint)),
                    const Icon(Icons.chevron_right, size: 16),
                  ]),
                  onTap: () => context.push(AppRoutes.chatbot, extra: c.plantId),
                ));
            });
        }));
  }

  String _fmt(DateTime? dt) {
    if (dt == null) return '';
    final diff = DateTime.now().difference(dt);
    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}
