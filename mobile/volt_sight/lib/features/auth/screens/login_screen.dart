import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_error.dart';
import '../../../core/l10n.dart';
import '../../../core/theme.dart';
import '../../../core/validators.dart';
import '../../../core/widgets/common.dart';
import '../auth_cubit.dart';

/// 01.5 Login, also 10.4 Session ended (banner) and 10.5 Too many attempts.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  bool _sessionEnded = false;
  String? _error;

  // 429: the button is off for a minute.
  Timer? _cooldown;
  int _secondsLeft = 0;

  @override
  void initState() {
    super.initState();
    final s = context.read<AuthCubit>().state;
    if (s is Unauthenticated) {
      _email.text = s.email ?? '';
      _sessionEnded = s.sessionEnded;
    }
  }

  @override
  void dispose() {
    _cooldown?.cancel();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _startCooldown() {
    _secondsLeft = 60;
    _cooldown?.cancel();
    _cooldown = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) t.cancel();
    });
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await context.read<AuthCubit>().login(_email.text, _password.text);
      // The router sends us to Home when the state becomes Authenticated.
    } on ApiError catch (e) {
      if (!mounted) return;
      if (e.status == 429) _startCooldown();
      setState(() => _error = e.status == 429 ? context.l10n.tooManyAttempts : errorText(context, e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final v = Validators(l);
    final coolingDown = _secondsLeft > 0;

    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 80, 24, 24),
            children: [
              Text(l.loginTitle,
                  style: Theme.of(context)
                      .textTheme
                      .headlineLarge
                      ?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(l.loginSubtitle,
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 17)),
              const SizedBox(height: 28),
              if (_sessionEnded) ...[
                _Banner(icon: Icons.schedule_rounded, text: l.sessionEnded, color: AppColors.amber),
                const SizedBox(height: 16),
              ],
              TextFormField(
                controller: _email,
                validator: v.email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                textDirection: TextDirection.ltr,
                autocorrect: false,
                decoration: InputDecoration(labelText: l.email),
              ),
              const SizedBox(height: 16),
              PasswordField(
                controller: _password,
                label: l.password,
                validator: v.required,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => coolingDown ? null : _submit(),
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: () => context.push('/forgot-password', extra: _email.text),
                  child: Text(l.forgotPassword, style: const TextStyle(fontSize: 16)),
                ),
              ),
              if (_error != null) ...[
                _Banner(icon: Icons.error_outline_rounded, text: _error!, color: AppColors.coral),
                const SizedBox(height: 16),
              ],
              PrimaryButton(
                label: coolingDown ? l.waitSeconds(_secondsLeft) : l.signIn,
                loading: _loading,
                onPressed: coolingDown ? null : _submit,
              ),
              const SizedBox(height: 40),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(l.newHere, style: const TextStyle(color: AppColors.textMuted, fontSize: 17)),
                  TextButton(
                    onPressed: () => context.push('/register'),
                    child: Text(l.createAccount,
                        style: const TextStyle(
                            color: AppColors.amber, fontSize: 17, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.icon, required this.text, required this.color});
  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppTheme.radius),
          border: Border.all(color: color.withValues(alpha: 0.45)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 12),
            Expanded(child: Text(text, style: TextStyle(color: color, fontSize: 16))),
          ],
        ),
      );
}
