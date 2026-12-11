import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../routing/app_router.dart';
import '../../widgets/common/flora_button.dart';
import '../../widgets/common/flora_text_field.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});
  @override ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;

  @override void dispose() { _emailCtrl.dispose(); _passCtrl.dispose(); super.dispose(); }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref.read(authProvider.notifier)
        .login(email: _emailCtrl.text.trim(), password: _passCtrl.text);
    if (!mounted) return;
    if (ok) {
      context.go(AppRoutes.home);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(ref.read(authProvider).errorMessage ?? 'Login failed.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = ref.watch(authProvider).status == AuthStatus.loading;
    return Scaffold(
      body: SafeArea(child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SizedBox(height: 40),
          Center(child: Column(children: [
            Container(width: 72, height: 72,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppTheme.primaryGreen, AppTheme.primaryGreenLight]),
                borderRadius: BorderRadius.circular(20)),
              child: const Icon(Icons.eco, size: 44, color: Colors.white)),
            const SizedBox(height: 12),
            Text('FloraAI', style: Theme.of(context).textTheme.headlineLarge),
          ])),
          const SizedBox(height: 40),
          Text('Welcome back', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 4),
          Text('Sign in to continue', style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: AppTheme.textSecondary)),
          const SizedBox(height: 32),
          FloraTextField(label: 'Email', hint: 'you@example.com', controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              validator: (v) {
                if (v == null || v.isEmpty) return 'Email is required.';
                if (!v.contains('@')) return 'Enter a valid email.';
                return null;
              }),
          const SizedBox(height: 20),
          FloraTextField(label: 'Password', hint: '••••••••', controller: _passCtrl,
              obscureText: _obscure,
              suffixIcon: IconButton(
                  icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                  onPressed: () => setState(() => _obscure = !_obscure)),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Password is required.';
                if (v.length < 6) return 'At least 6 characters required.';
                return null;
              }),
          const SizedBox(height: 8),
          Align(alignment: Alignment.centerRight,
              child: TextButton(onPressed: () => context.push(AppRoutes.forgotPassword),
                  child: const Text('Forgot password?'))),
          const SizedBox(height: 24),
          SizedBox(width: double.infinity,
              child: FloraButton(label: 'Sign In', onPressed: _login, isLoading: loading)),
          const SizedBox(height: 20),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text("Don't have an account?", style: Theme.of(context).textTheme.bodyMedium),
            TextButton(onPressed: () => context.go(AppRoutes.register), child: const Text('Register')),
          ]),
        ])))));
  }
}
