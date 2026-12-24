import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_error.dart';
import '../../../core/l10n.dart';
import '../../../core/theme.dart';
import '../../../core/validators.dart';
import '../../../core/widgets/common.dart';
import '../auth_cubit.dart';

/// 01.8 Forgot password. The API always answers 202, so the message is always the same.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, this.initialEmail});
  final String? initialEmail;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _form = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.initialEmail);
  bool _loading = false;
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await context.read<AuthCubit>().forgotPassword(_email.text);
      if (mounted) setState(() => _sent = true);
    } on ApiError catch (e) {
      if (mounted) showSnack(context, errorText(context, e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _form,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                  children: [
                    BackHeader(title: l.forgotTitle, subtitle: l.forgotSubtitle),
                    TextFormField(
                      controller: _email,
                      validator: Validators(l).email,
                      keyboardType: TextInputType.emailAddress,
                      textDirection: TextDirection.ltr,
                      autocorrect: false,
                      decoration: InputDecoration(labelText: l.email),
                    ),
                    if (_sent) ...[
                      const SizedBox(height: 16),
                      AppCard(
                        child: Row(
                          children: [
                            const Icon(Icons.mark_email_read_outlined, color: AppColors.green),
                            const SizedBox(width: 12),
                            Expanded(
                                child: Text(l.codeSent,
                                    style: const TextStyle(fontSize: 16, height: 1.4))),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                child: _sent
                    ? Column(
                        children: [
                          FilledButton(
                            onPressed: () => context.push('/reset-password'),
                            child: Text(l.enterCode),
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: _loading ? null : _send,
                            child: Text(l.sendAgain, style: const TextStyle(fontSize: 17)),
                          ),
                        ],
                      )
                    : PrimaryButton(label: l.sendCode, loading: _loading, onPressed: _send),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
