import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_error.dart';
import '../../../core/l10n.dart';
import '../../../core/theme.dart';
import '../../../core/validators.dart';
import '../../../core/widgets/common.dart';
import '../../auth/auth_cubit.dart';

/// 02.2 Personal details and language. The email is shown but cannot change.
class PersonalDetailsScreen extends StatefulWidget {
  const PersonalDetailsScreen({super.key});

  @override
  State<PersonalDetailsScreen> createState() => _PersonalDetailsScreenState();
}

class _PersonalDetailsScreenState extends State<PersonalDetailsScreen> {
  final _form = GlobalKey<FormState>();
  late final _user = context.read<AuthCubit>().user!;
  late final _name = TextEditingController(text: _user.fullName);
  late final _mobile = TextEditingController(text: _user.mobile);
  late String _language = _user.language;
  Map<String, String> _fieldErrors = {};
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _mobile.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _fieldErrors = {});
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await context.read<AuthCubit>().saveProfile(_name.text, _mobile.text, _language);
      if (!mounted) return;
      showSnack(context, context.l10n.detailsSaved);
      context.pop();
    } on ApiError catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        // Field errors come with a capital first letter, e.g. "Mobile".
        _fieldErrors = {for (final f in e.fieldErrors.entries) f.key.toLowerCase(): f.value.first};
      });
      if (_fieldErrors.isEmpty) showSnack(context, errorText(context, e));
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showSnack(context, errorText(context, e));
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
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            children: [
              BackHeader(title: l.personalDetails, subtitle: l.personalDetailsSub),
              TextFormField(
                controller: _name,
                validator: v.fullName,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(labelText: l.fullName, errorText: _fieldErrors['fullname']),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _mobile,
                validator: v.mobile,
                keyboardType: TextInputType.phone,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(labelText: l.mobile, errorText: _fieldErrors['mobile']),
              ),
              const SizedBox(height: 14),
              TextFormField(
                initialValue: _user.email,
                enabled: false,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(
                  labelText: l.email,
                  helperText: l.emailLocked,
                  suffixIcon: const Icon(Icons.lock_outline_rounded, color: AppColors.textMuted),
                ),
              ),
              const SizedBox(height: 24),
              Text(l.languageLabel, style: const TextStyle(color: AppColors.textMuted, fontSize: 15)),
              const SizedBox(height: 8),
              SegmentedPicker<String>(
                options: const {'ar': 'العربية', 'en': 'English'},
                selected: _language,
                onChanged: (lang) => setState(() => _language = lang),
              ),
              const SizedBox(height: 8),
              Text(l.languageNote, style: const TextStyle(color: AppColors.textMuted, fontSize: 14)),
              const SizedBox(height: 28),
              PrimaryButton(label: l.save, loading: _saving, onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}

/// 02.3 Change password while logged in.
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  String? _currentError;
  bool _saving = false;

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _currentError = null);
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await context.read<AuthCubit>().changePassword(_current.text, _new.text);
      if (!mounted) return;
      showSnack(context, context.l10n.passwordUpdated);
      context.pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      // 400 "The current password is incorrect." (WRONG_PASSWORD).
      if (e is ApiError && (e.code == 'WRONG_PASSWORD' || (e.status == 400 && e.fieldErrors.isEmpty))) {
        setState(() => _currentError = context.l10n.errWrongPassword);
      } else {
        showSnack(context, errorText(context, e));
      }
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
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            children: [
              BackHeader(title: l.changePassword),
              PasswordField(
                controller: _current,
                label: l.currentPassword,
                validator: v.required,
                textInputAction: TextInputAction.next,
              ),
              if (_currentError != null)
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 16, top: 6),
                  child: Text(_currentError!, style: const TextStyle(color: AppColors.coral, fontSize: 13)),
                ),
              const SizedBox(height: 14),
              PasswordField(
                controller: _new,
                label: l.newPassword,
                validator: v.password,
                helperText: l.passwordHint,
                onSubmitted: (_) => _save(),
              ),
              const SizedBox(height: 28),
              PrimaryButton(label: l.changePassword, loading: _saving, onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}

/// 02.5 Delete account: needs the password; cannot be undone.
class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  String? _error;
  bool _deleting = false;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    setState(() => _error = null);
    if (!_form.currentState!.validate()) return;
    setState(() => _deleting = true);
    try {
      // On success the router goes to Login by itself.
      await context.read<AuthCubit>().deleteAccount(_password.text);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _deleting = false;
        _error = e is ApiError && (e.code == 'WRONG_PASSWORD' || (e.status == 400 && e.fieldErrors.isEmpty))
            ? context.l10n.errWrongPassword
            : errorText(context, e);
      });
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
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            children: [
              BackHeader(title: l.deleteAccount),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.coral.withValues(alpha: 0.5)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: AppColors.coral),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.deleteAccountTitle,
                              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 6),
                          Text(l.deleteAccountBody,
                              style: const TextStyle(color: AppColors.textMuted, fontSize: 15)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              PasswordField(
                controller: _password,
                label: l.password,
                validator: v.required,
                onSubmitted: (_) => _delete(),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 16, top: 6),
                  child: Text(_error!, style: const TextStyle(color: AppColors.coral, fontSize: 13)),
                ),
              const SizedBox(height: 28),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: AppColors.coral),
                onPressed: _deleting ? null : _delete,
                child: _deleting
                    ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                    : Text(l.deleteMyAccount),
              ),
              const SizedBox(height: 10),
              OutlinedButton(onPressed: () => context.pop(), child: Text(l.keepMyAccount)),
            ],
          ),
        ),
      ),
    );
  }
}
