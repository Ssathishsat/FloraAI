import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../../core/theme/app_theme.dart';
import '../../models/chat_model.dart';

class ChatBubble extends StatelessWidget {
  final ChatMessage message;
  final VoidCallback? onSpeak;
  const ChatBubble({super.key, required this.message, this.onSpeak});

  bool get _isUser => message.role == MessageRole.user;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        mainAxisAlignment: _isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!_isUser) ...[
            const CircleAvatar(radius: 16, backgroundColor: AppTheme.primaryGreen,
                child: Icon(Icons.eco, size: 18, color: Colors.white)),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: _isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: _isUser ? AppTheme.primaryGreen : AppTheme.surfaceWhite,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(16), topRight: const Radius.circular(16),
                      bottomLeft: Radius.circular(_isUser ? 16 : 4),
                      bottomRight: Radius.circular(_isUser ? 4 : 16)),
                    boxShadow: [BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 4, offset: const Offset(0, 2))]),
                  child: message.text != null
                      ? _isUser
                          ? Text(message.text!, style: const TextStyle(color: Colors.white, fontSize: 14))
                          : MarkdownBody(data: message.text!,
                              styleSheet: MarkdownStyleSheet(p: const TextStyle(fontSize: 14)))
                      : const Text('📷 Image sent', style: TextStyle(fontSize: 14))),
                if (!_isUser && message.sources.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text('Sources: ${message.sources.take(2).join(', ')}',
                        style: const TextStyle(fontSize: 10, color: AppTheme.textHint))),
                if (!_isUser && message.isUncertain)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.info_outline, size: 12, color: AppTheme.cautionColor),
                      const SizedBox(width: 4),
                      const Text('Low confidence answer',
                          style: TextStyle(fontSize: 10, color: AppTheme.cautionColor)),
                    ])),
                if (!_isUser && onSpeak != null)
                  IconButton(icon: const Icon(Icons.volume_up_outlined, size: 16),
                      padding: EdgeInsets.zero, constraints: const BoxConstraints(),
                      color: AppTheme.textHint, onPressed: onSpeak),
              ])),
          if (_isUser) ...[
            const SizedBox(width: 8),
            const CircleAvatar(radius: 16, backgroundColor: AppTheme.accentGreen,
                child: Icon(Icons.person, size: 18, color: AppTheme.primaryGreen)),
          ],
        ]));
  }
}
