import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../routing/app_router.dart';
import '../../widgets/common/flora_button.dart';
import '../../widgets/common/flora_text_field.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});
  @override ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscure = true;

  @override void dispose() {
    _nameCtrl.dispose(); _emailCtrl.dispose();
    _passCtrl.dispose(); _confirmCtrl.dispose(); super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref.read(authProvider.notifier).register(
        name: _nameCtrl.text.trim(), email: _emailCtrl.text.trim(), password: _passCtrl.text);
    if (!mounted) return;
    if (ok) {
      context.go(AppRoutes.home);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(ref.read(authProvider).errorMessage ?? 'Registration failed.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = ref.watch(authProvider).status == AuthStatus.loading;
    return Scaffold(
      appBar: AppBar(title: const Text('Create Account')),
      body: SafeArea(child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Join FloraAI', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 4),
          Text('Create a free account to get started.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.textSecondary)),
          const SizedBox(height: 32),
          FloraTextField(label: 'Full Name', hint: 'Your name', controller: _nameCtrl,
              validator: (v) => (v == null || v.isEmpty) ? 'Name is required.' : null),
          const SizedBox(height: 20),
          FloraTextField(label: 'Email', hint: 'you@example.com', controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              validator: (v) {
                if (v == null || v.isEmpty) return 'Email is required.';
                if (!v.contains('@')) return 'Enter a valid email.';
                return null;
              }),
          const SizedBox(height: 20),
          FloraTextField(label: 'Password', hint: 'Min 6 characters', controller: _passCtrl,
              obscureText: _obscure,
              suffixIcon: IconButton(
                  icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                  onPressed: () => setState(() => _obscure = !_obscure)),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Password is required.';
                if (v.length < 6) return 'At least 6 characters required.';
                return null;
              }),
          const SizedBox(height: 20),
          FloraTextField(label: 'Confirm Password', hint: 'Re-enter password',
              controller: _confirmCtrl, obscureText: _obscure,
              validator: (v) => v != _passCtrl.text ? 'Passwords do not match.' : null),
          const SizedBox(height: 32),
          SizedBox(width: double.infinity,
              child: FloraButton(label: 'Create Account', onPressed: _register, isLoading: loading)),
          const SizedBox(height: 20),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text('Already have an account?', style: Theme.of(context).textTheme.bodyMedium),
            TextButton(onPressed: () => context.go(AppRoutes.login), child: const Text('Sign In')),
          ]),
        ])))));
  }
}
