import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/auth_providers.dart';
import '../../core/errors.dart';
import '../../core/legal/consent_repository.dart';
import '../../design_system/design_system.dart';
import 'auth_widgets.dart';

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _agreed = false;
  bool _busy = false;
  String? _error;
  String? _info;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  bool get _valid =>
      looksLikeEmail(_email.text) && _password.text.length >= 8 && _agreed;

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

  Future<void> _create() => _run(() async {
    final repo = ref.read(authRepositoryProvider);
    ref.read(coreConsentPendingProvider.notifier).set(true);
    final hasSession = await repo.signUpWithEmail(
      _email.text.trim(),
      _password.text,
    );
    if (!mounted) return;
    if (hasSession) {
      context.go('/create');
    } else {
      ref.read(coreConsentPendingProvider.notifier).set(false);
      setState(
        () => _info = 'Check your email to confirm your address, then log in.',
      );
    }
  });

  Future<void> _oauth(Future<void> Function() sign) => _run(() async {
    if (!_agreed) {
      setState(
        () => _error = 'Please agree to the Terms and Privacy Policy first.',
      );
      return;
    }
    ref.read(coreConsentPendingProvider.notifier).set(true);
    await sign();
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
              Text('Create your account', style: ReText.heading(28)),
              const SizedBox(height: 6),
              Text(
                'Your character starts in under 5 minutes.',
                style: ReText.ui(14, color: ReColors.muted),
              ),
              const SizedBox(height: 22),
              SocialButton(
                label: 'Continue with Google',
                onPressed: _busy
                    ? null
                    : () => _oauth(
                        () =>
                            ref.read(authRepositoryProvider).signInWithGoogle(),
                      ),
              ),
              const SizedBox(height: 10),
              SocialButton(
                label: 'Continue with Apple',
                onPressed: _busy
                    ? null
                    : () => _oauth(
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
                hint: 'At least 8 characters',
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 14),
              _Agree(
                value: _agreed,
                onChanged: (v) => setState(() => _agreed = v),
              ),
              if (_error != null) ...[
                const SizedBox(height: 14),
                FormMessage(_error!),
              ],
              if (_info != null) ...[
                const SizedBox(height: 14),
                FormMessage(_info!, isError: false),
              ],
              const SizedBox(height: 24),
              ReButton(
                expand: true,
                label: _busy ? 'Creating…' : 'Create account',
                onPressed: _valid && !_busy ? _create : null,
              ),
              const SizedBox(height: 16),
              Center(
                child: TextButton(
                  onPressed: () => context.pushReplacement('/login'),
                  child: Text.rich(
                    TextSpan(
                      style: ReText.ui(14, color: ReColors.muted),
                      children: [
                        const TextSpan(text: 'Already playing? '),
                        TextSpan(
                          text: 'Log in',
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

class _Agree extends StatefulWidget {
  const _Agree({required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  State<_Agree> createState() => _AgreeState();
}

class _AgreeState extends State<_Agree> {
  late final TapGestureRecognizer _termsTap;
  late final TapGestureRecognizer _privacyTap;

  @override
  void initState() {
    super.initState();
    _termsTap = TapGestureRecognizer()
      ..onTap = () => context.push('/legal/terms');
    _privacyTap = TapGestureRecognizer()
      ..onTap = () => context.push('/legal/privacy');
  }

  @override
  void dispose() {
    _termsTap.dispose();
    _privacyTap.dispose();
    super.dispose();
  }

  bool get value => widget.value;
  ValueChanged<bool> get onChanged => widget.onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          checked: value,
          label: 'I agree to the Terms and Privacy Policy',
          onTap: () => onChanged(!value),
          excludeSemantics: true,
          child: InkWell(
            onTap: () => onChanged(!value),
            child: SizedBox.square(
              dimension: ReSpace.touch,
              child: Center(
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: value ? ReColors.ink : ReColors.surface,
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(
                      color: value ? ReColors.ink : ReColors.borderStrong,
                      width: 1.5,
                    ),
                  ),
                  child: value
                      ? const Center(
                          child: ReIcon(
                            ReIconId.check,
                            size: 14,
                            color: ReColors.surface,
                          ),
                        )
                      : null,
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text.rich(
              TextSpan(
                style: ReText.ui(13, color: ReColors.bodyOnLight, height: 1.45),
                children: [
                  const TextSpan(text: 'I agree to the '),
                  TextSpan(
                    text: 'Terms',
                    recognizer: _termsTap,
                    style: ReText.ui(
                      13,
                      weight: 600,
                      color: ReColors.accentText,
                    ),
                  ),
                  const TextSpan(text: ' and '),
                  TextSpan(
                    text: 'Privacy Policy',
                    recognizer: _privacyTap,
                    style: ReText.ui(
                      13,
                      weight: 600,
                      color: ReColors.accentText,
                    ),
                  ),
                  const TextSpan(
                    text:
                        '. Health and finance access is asked separately, per source.',
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
