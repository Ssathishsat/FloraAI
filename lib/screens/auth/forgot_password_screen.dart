import 'package:flutter/material.dart';
import '../../widgets/common/flora_button.dart';
import '../../widgets/common/flora_text_field.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  bool _sent = false, _loading = false;
  @override void dispose() { _emailCtrl.dispose(); super.dispose(); }

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    await Future.delayed(const Duration(seconds: 1)); // TODO: wire to backend
    setState(() { _loading = false; _sent = true; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reset Password')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _sent
            ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.mark_email_read_outlined, size: 72, color: Color(0xFF2E7D32)),
                const SizedBox(height: 16),
                Text('Check your email', style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text('We have sent password reset instructions to ${_emailCtrl.text.trim()}.',
                    textAlign: TextAlign.center),
              ])
            : Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const SizedBox(height: 20),
                Text('Forgot your password?', style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 8),
                const Text('Enter your registered email and we will send you reset instructions.'),
                const SizedBox(height: 32),
                FloraTextField(label: 'Email', hint: 'you@example.com', controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Email is required.';
                      if (!v.contains('@')) return 'Enter a valid email.';
                      return null;
                    }),
                const SizedBox(height: 28),
                SizedBox(width: double.infinity,
                    child: FloraButton(label: 'Send Reset Link', onPressed: _send, isLoading: _loading)),
              ]))));
  }
}
