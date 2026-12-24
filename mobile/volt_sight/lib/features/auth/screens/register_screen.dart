import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_error.dart';
import '../../../core/l10n.dart';
import '../../../core/theme.dart';
import '../../../core/validators.dart';
import '../../../core/widgets/common.dart';
import '../../settings/locale_cubit.dart';
import '../auth_cubit.dart';

/// 01.6 Create account (and 11.2 in Arabic).
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _mobile = TextEditingController();
  final _password = TextEditingController();
  late final TapGestureRecognizer _privacyTap;
  bool _accepted = false;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _privacyTap = TapGestureRecognizer()..onTap = _openPrivacy;
  }

  @override
  void dispose() {
    _privacyTap.dispose();
    for (final c in [_name, _email, _mobile, _password]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _openPrivacy() async {
    final accepted = await context.push<bool>('/privacy');
    if (accepted != null) setState(() => _accepted = accepted);
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final l = context.l10n;
    if (!_accepted) {
      showSnack(context, l.mustAcceptPrivacy);
      return;
    }
    setState(() => _loading = true);
    try {
      await context.read<AuthCubit>().register(
            fullName: _name.text,
            email: _email.text,
            mobile: _mobile.text,
            password: _password.text,
            language: context.read<LocaleCubit>().state,
            acceptPrivacyNotice: _accepted,
          );
    } on ApiError catch (e) {
      if (mounted) showSnack(context, errorText(context, e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final v = Validators(l);
    final language = context.watch<LocaleCubit>().state;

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
                    BackHeader(title: l.createAccount),
                    TextFormField(
                      controller: _name,
                      validator: v.fullName,
                      textInputAction: TextInputAction.next,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(labelText: l.fullName),
                    ),
                    const SizedBox(height: 16),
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
                    TextFormField(
                      controller: _mobile,
                      validator: v.mobile,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      textDirection: TextDirection.ltr,
                      decoration: InputDecoration(labelText: l.mobile, hintText: '0791234567'),
                    ),
                    const SizedBox(height: 16),
                    PasswordField(
                      controller: _password,
                      label: l.password,
                      validator: v.password,
                      helperText: l.passwordHint,
                    ),
                    const SizedBox(height: 20),
                    Text(l.appLanguage,
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 16)),
                    const SizedBox(height: 10),
                    // Changing it here switches the app language right away.
                    SegmentedPicker<String>(
                      options: const {'ar': 'العربية', 'en': 'English'},
                      selected: language,
                      onChanged: context.read<LocaleCubit>().set,
                    ),
                    const SizedBox(height: 20),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Checkbox(
                          value: _accepted,
                          onChanged: (x) => setState(() => _accepted = x ?? false),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: Text.rich(
                              TextSpan(
                                style: const TextStyle(color: AppColors.textMuted, fontSize: 16),
                                children: [
                                  TextSpan(text: l.acceptPrivacyPrefix),
                                  TextSpan(
                                    text: l.privacyNoticeLink,
                                    recognizer: _privacyTap,
                                    style: const TextStyle(
                                        color: AppColors.amber, fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                child: PrimaryButton(label: l.createAccount, loading: _loading, onPressed: _submit),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
