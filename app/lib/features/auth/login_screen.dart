import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/auth_providers.dart';
import '../../core/errors.dart';
import '../../design_system/design_system.dart';
import 'auth_widgets.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;
  String? _info;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  bool get _valid => looksLikeEmail(_email.text) && _password.text.isNotEmpty;

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    try {
      await action();
    } catch (e) {
      if (mounted) setState(() => _error = describeError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _login() => _run(() async {
    await ref
        .read(authRepositoryProvider)
        .signInWithEmail(_email.text.trim(), _password.text);
    if (mounted) context.go('/');
  });

  Future<void> _forgot() => _run(() async {
    if (!looksLikeEmail(_email.text)) {
      setState(() => _error = 'Enter your email above first.');
      return;
    }
    await ref
        .read(authRepositoryProvider)
        .sendPasswordReset(_email.text.trim());
    if (mounted) {
      setState(
        () =>
            _info = 'If that email has an account, a reset link is on its way.',
      );
    }
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const BackSquare(),
              const SizedBox(height: 22),
              Text('Welcome back', style: ReText.heading(28)),
              const SizedBox(height: 6),
              Text(
                'Your streak is waiting.',
                style: ReText.ui(14, color: ReColors.muted),
              ),
              const SizedBox(height: 22),
              SocialButton(
                label: 'Continue with Google',
                onPressed: _busy
                    ? null
                    : () => _run(
                        () =>
                            ref.read(authRepositoryProvider).signInWithGoogle(),
                      ),
              ),
              const SizedBox(height: 10),
              SocialButton(
                label: 'Continue with Apple',
                onPressed: _busy
                    ? null
                    : () => _run(
                        () =>
                            ref.read(authRepositoryProvider).signInWithApple(),
                      ),
              ),
              const SizedBox(height: 22),
              const OrDivider(),
              const SizedBox(height: 22),
              ReTextField(
                label: 'Email',
                hint: 'you@email.com',
                icon: ReIconId.mail,
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 14),
              PasswordField(
                controller: _password,
                hint: 'Your password',
                onChanged: (_) => setState(() {}),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _busy ? null : _forgot,
                  child: Text(
                    'Forgot password?',
                    style: ReText.ui(
                      13,
                      weight: 600,
                      color: ReColors.accentText,
                    ),
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 6),
                FormMessage(_error!),
              ],
              if (_info != null) ...[
                const SizedBox(height: 6),
                FormMessage(_info!, isError: false),
              ],
              const SizedBox(height: 24),
              ReButton(
                expand: true,
                label: _busy ? 'Logging in…' : 'Log in',
                onPressed: _valid && !_busy ? _login : null,
              ),
              const SizedBox(height: 16),
              Center(
                child: TextButton(
                  onPressed: () => context.pushReplacement('/signup'),
                  child: Text.rich(
                    TextSpan(
                      style: ReText.ui(14, color: ReColors.muted),
                      children: [
                        const TextSpan(text: 'New here? '),
                        TextSpan(
                          text: 'Create an account',
                          style: ReText.ui(
                            14,
                            weight: 600,
                            color: ReColors.accentText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
