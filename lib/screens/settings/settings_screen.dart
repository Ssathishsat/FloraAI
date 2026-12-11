import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/chat_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});
  @override ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _notifications = false, _tts = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    setState(() { _notifications = p.getBool('notifications') ?? false; _tts = p.getBool('tts_enabled') ?? true; });
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('notifications', _notifications); await p.setBool('tts_enabled', _tts);
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(selectedLanguageProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(children: [
        _SLabel('Language'),
        ListTile(
          leading: const Icon(Icons.language),
          title: const Text('App Language'),
          trailing: DropdownButton<String>(
            value: lang, underline: const SizedBox(),
            items: const [
              DropdownMenuItem(value: 'en', child: Text('English')),
              DropdownMenuItem(value: 'ta', child: Text('தமிழ் (Tamil)')),
              DropdownMenuItem(value: 'hi', child: Text('हिंदी (Hindi)')),
            ],
            onChanged: (v) {
              if (v != null) {
                ref.read(selectedLanguageProvider.notifier).state = v;
                SharedPreferences.getInstance().then((p) => p.setString(AppConstants.languageKey, v));
              }
            })),
        _SLabel('Voice'),
        SwitchListTile(
          title: const Text('Text-to-Speech'),
          subtitle: const Text('Read chatbot responses aloud'),
          value: _tts, activeThumbColor: AppTheme.primaryGreen,
          onChanged: (v) { setState(() => _tts = v); _save(); }),
        _SLabel('Notifications'),
        SwitchListTile(
          title: const Text('Push Notifications'),
          subtitle: const Text('Receive updates and tips'),
          value: _notifications, activeThumbColor: AppTheme.primaryGreen,
          onChanged: (v) { setState(() => _notifications = v); _save(); }),
        _SLabel('About'),
        const ListTile(leading: Icon(Icons.info_outline), title: Text('App Version'),
            trailing: Text('1.0.0', style: TextStyle(color: AppTheme.textHint))),
        ListTile(leading: const Icon(Icons.privacy_tip_outlined), title: const Text('Privacy Policy'),
            trailing: const Icon(Icons.open_in_new, size: 16), onTap: () {}),
        ListTile(leading: const Icon(Icons.description_outlined), title: const Text('Terms of Service'),
            trailing: const Icon(Icons.open_in_new, size: 16), onTap: () {}),
        _SLabel('Safety Disclaimer'),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.warningColor.withAlpha(15), borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.warningColor.withAlpha(80))),
            child: const Text(
              '⚠️ FloraAI provides plant information for educational purposes only. '
              'AI identification can be incorrect. Never consume any plant based solely on AI output. '
              'For health decisions, consult a qualified medical professional.',
              style: TextStyle(fontSize: 12, color: AppTheme.warningColor)))),
      ]));
  }
}

class _SLabel extends StatelessWidget {
  final String label; const _SLabel(this.label);
  @override Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
    child: Text(label, style: const TextStyle(
        fontSize: 12, fontWeight: FontWeight.w700,
        color: AppTheme.primaryGreen, letterSpacing: 0.8)));
}
