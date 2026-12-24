import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_error.dart';
import '../../../core/l10n.dart';
import '../../../core/theme.dart';
import '../../../core/validators.dart';
import '../../../core/widgets/common.dart';
import '../auth_cubit.dart';

/// 01.9 Reset password with the code from the email.
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _code = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  String? _codeError;

  @override
  void dispose() {
    _code.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _codeError = null);
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await context.read<AuthCubit>().resetPassword(_code.text, _password.text);
      if (!mounted) return;
      showSnack(context, context.l10n.passwordChanged);
      context.go('/login');
    } on ApiError catch (e) {
      if (!mounted) return;
      if (e.code == 'INVALID_RESET_CODE') {
        setState(() => _codeError = errorText(context, e));
      } else {
        showSnack(context, errorText(context, e));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final v = Validators(l);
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
                    BackHeader(title: l.resetTitle, subtitle: l.resetSubtitle),
                    TextFormField(
                      controller: _code,
                      validator: v.required,
                      textDirection: TextDirection.ltr,
                      autocorrect: false,
                      decoration: InputDecoration(labelText: l.resetCode, errorText: _codeError),
                    ),
                    const SizedBox(height: 16),
                    PasswordField(
                      controller: _password,
                      label: l.newPassword,
                      validator: v.password,
                      helperText: l.passwordHint,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                child: Column(
                  children: [
                    PrimaryButton(label: l.saveNewPassword, loading: _loading, onPressed: _save),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => context.pop(),
                      child: Text(l.sendNewCode,
                          style: const TextStyle(
                              fontSize: 17, color: AppColors.text, fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
