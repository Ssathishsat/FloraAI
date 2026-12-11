import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:speech_to_text/speech_to_text.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/chat_provider.dart';
import '../../models/chat_model.dart';
import '../../widgets/chat/chat_bubble.dart';

class ChatbotScreen extends ConsumerStatefulWidget {
  final String? plantId;
  const ChatbotScreen({super.key, this.plantId});
  @override ConsumerState<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends ConsumerState<ChatbotScreen> {
  final _textCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final _tts = FlutterTts();
  final _stt = SpeechToText();
  final _picker = ImagePicker();
  bool _sttAvailable = false, _listening = false;

  static const _suggestions = [
    'What are its uses?', 'Is this plant edible?',
    'What does research say?', 'Is it toxic?',
    'How can I grow this plant?', 'Tell me in Tamil.',
  ];

  @override
  void initState() {
    super.initState();
    _initStt(); _initTts();
  }

  Future<void> _initStt() async {
    _sttAvailable = await _stt.initialize();
    if (mounted) setState(() {});
  }

  Future<void> _initTts() async {
    await _tts.setLanguage('en-US'); await _tts.setSpeechRate(0.9);
  }

  @override void dispose() {
    _textCtrl.dispose(); _scrollCtrl.dispose();
    _tts.stop(); _stt.stop(); super.dispose();
  }

  String get _lang => ref.read(selectedLanguageProvider);
  ({String? plantId, String language}) get _params =>
      (plantId: widget.plantId, language: _lang);

  Future<void> _send() async {
    final text = _textCtrl.text.trim();
    if (text.isEmpty) return;
    _textCtrl.clear();
    await ref.read(chatProvider(_params).notifier).sendText(text);
    _scrollBottom();
  }

  Future<void> _sendImage() async {
    final xfile = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (xfile == null) return;
    final q = _textCtrl.text.trim();
    _textCtrl.clear();
    await ref.read(chatProvider(_params).notifier)
        .sendImage(File(xfile.path), question: q.isNotEmpty ? q : null);
    _scrollBottom();
  }

  Future<void> _toggleMic() async {
    if (_listening) {
      await _stt.stop(); setState(() => _listening = false);
    } else {
      final l = _lang == 'ta' ? 'ta-IN' : _lang == 'hi' ? 'hi-IN' : 'en-US';
      await _stt.listen(
        onResult: (r) {
          if (r.finalResult) {
            _textCtrl.text = r.recognizedWords;
            setState(() => _listening = false);
          }
        },
        listenOptions: SpeechListenOptions(localeId: l));
      setState(() => _listening = true);
    }
  }

  Future<void> _speak(String text) async {
    final l = _lang == 'ta' ? 'ta-IN' : _lang == 'hi' ? 'hi-IN' : 'en-US';
    await _tts.setLanguage(l); await _tts.speak(text);
  }

  void _scrollBottom() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (_scrollCtrl.hasClients) {
      _scrollCtrl.animateTo(_scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    }
  });

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatProvider(_params));
    final lang = ref.watch(selectedLanguageProvider);

    ref.listen(chatProvider(_params), (_, next) {
      if (next.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(next.errorMessage!)));
        ref.read(chatProvider(_params).notifier).clearError();
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Row(children: [
          Icon(Icons.eco, color: AppTheme.primaryGreen),
          SizedBox(width: 8), Text('FloraAI Assistant'),
        ]),
        actions: [
          PopupMenuButton<String>(
            icon: Text(lang == 'ta' ? '🇮🇳 TA' : lang == 'hi' ? '🇮🇳 HI' : '🇬🇧 EN',
                style: const TextStyle(fontSize: 12)),
            onSelected: (l) => ref.read(selectedLanguageProvider.notifier).state = l,
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'en', child: Text('English')),
              PopupMenuItem(value: 'ta', child: Text('தமிழ் (Tamil)')),
              PopupMenuItem(value: 'hi', child: Text('हिंदी (Hindi)')),
            ]),
        ]),
      body: Column(children: [
        if (widget.plantId != null)
          Container(width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: AppTheme.accentGreen,
            child: Text('Discussing: ${widget.plantId}',
                style: const TextStyle(fontSize: 12, color: AppTheme.primaryGreen))),
        Expanded(
          child: chatState.messages.isEmpty
              ? _EmptyChat(suggestions: _suggestions,
                  onSuggestion: (s) { _textCtrl.text = s; _send(); })
              : ListView.builder(
                  controller: _scrollCtrl,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  itemCount: chatState.messages.length + (chatState.isLoading ? 1 : 0),
                  itemBuilder: (_, i) {
                    if (i == chatState.messages.length) return _TypingIndicator();
                    final msg = chatState.messages[i];
                    return ChatBubble(message: msg,
                      onSpeak: msg.role == MessageRole.assistant && msg.text != null
                          ? () => _speak(msg.text!) : null);
                  })),
        _InputBar(
          controller: _textCtrl, onSend: _send, onImage: _sendImage,
          onMic: _sttAvailable ? _toggleMic : null,
          isListening: _listening, isLoading: chatState.isLoading),
      ]));
  }
}

class _EmptyChat extends StatelessWidget {
  final List<String> suggestions;
  final void Function(String) onSuggestion;
  const _EmptyChat({required this.suggestions, required this.onSuggestion});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(24), children: [
    const SizedBox(height: 20),
    const Center(child: CircleAvatar(radius: 36, backgroundColor: AppTheme.accentGreen,
        child: Icon(Icons.eco, size: 36, color: AppTheme.primaryGreen))),
    const SizedBox(height: 12),
    const Center(child: Text('FloraAI Assistant',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
    const SizedBox(height: 6),
    const Center(child: Text('Ask anything about plants — uses, edibility, medicinal properties, and more.',
        textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: AppTheme.textSecondary))),
    const SizedBox(height: 24),
    const Text('Try asking:', style: TextStyle(fontWeight: FontWeight.w600)),
    const SizedBox(height: 10),
    Wrap(spacing: 8, runSpacing: 8,
        children: suggestions.map((s) => ActionChip(label: Text(s),
            onPressed: () => onSuggestion(s))).toList()),
  ]);
}

class _TypingIndicator extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    child: Row(children: [
      const CircleAvatar(radius: 16, backgroundColor: AppTheme.primaryGreen,
          child: Icon(Icons.eco, size: 18, color: Colors.white)),
      const SizedBox(width: 8),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(color: AppTheme.surfaceWhite, borderRadius: BorderRadius.circular(16)),
        child: const Row(mainAxisSize: MainAxisSize.min, children: [
          _Dot(0), SizedBox(width: 4), _Dot(200), SizedBox(width: 4), _Dot(400),
        ])),
    ]));
}

class _Dot extends StatefulWidget {
  final int delay; const _Dot(this.delay);
  @override State<_Dot> createState() => _DotState();
}
class _DotState extends State<_Dot> with SingleTickerProviderStateMixin {
  late AnimationController _c; late Animation<double> _a;
  @override void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 600))..repeat(reverse: true);
    _a = Tween<double>(begin: 0.4, end: 1).animate(_c);
    Future.delayed(Duration(milliseconds: widget.delay), () { if (mounted) _c.forward(); });
  }
  @override void dispose() { _c.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => FadeTransition(opacity: _a,
      child: const CircleAvatar(radius: 4, backgroundColor: AppTheme.primaryGreen));
}

class _InputBar extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend, onImage;
  final VoidCallback? onMic;
  final bool isListening, isLoading;
  const _InputBar({required this.controller, required this.onSend, required this.onImage,
      this.onMic, this.isListening = false, this.isLoading = false});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
    decoration: const BoxDecoration(color: AppTheme.surfaceWhite,
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)]),
    child: SafeArea(top: false, child: Row(children: [
      IconButton(icon: const Icon(Icons.attach_file), color: AppTheme.textSecondary,
          onPressed: isLoading ? null : onImage),
      Expanded(child: TextField(
        controller: controller, maxLines: 4, minLines: 1,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          hintText: isListening ? 'Listening...' : 'Ask about this plant...',
          filled: true, fillColor: AppTheme.backgroundWhite,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10)),
        onSubmitted: (_) => onSend())),
      if (onMic != null)
        IconButton(
          icon: Icon(isListening ? Icons.mic : Icons.mic_none,
              color: isListening ? AppTheme.dangerColor : AppTheme.textSecondary),
          onPressed: isLoading ? null : onMic),
      IconButton(
        icon: isLoading
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
            : const Icon(Icons.send, color: AppTheme.primaryGreen),
        onPressed: isLoading ? null : onSend),
    ])));
}
