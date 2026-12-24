import '../l10n/app_localizations.dart';

// Same rules as the backend (API-Contract §19).
final _jordanMobile = RegExp(r'^(\+9627|07)[789]\d{7}$');
final _strongPassword = RegExp(r'^(?=.*[A-Za-z])(?=.*\d).+$');
final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

class Validators {
  Validators(this.l);
  final AppLocalizations l;

  String? required(String? v) => (v == null || v.trim().isEmpty) ? l.vRequired : null;

  String? email(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return l.vRequired;
    return _email.hasMatch(t) && t.length <= 255 ? null : l.vEmail;
  }

  String? mobile(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return l.vRequired;
    return _jordanMobile.hasMatch(t) ? null : l.vMobile;
  }

  String? password(String? v) {
    final t = v ?? '';
    if (t.isEmpty) return l.vRequired;
    return t.length < 8 || t.length > 64 || !_strongPassword.hasMatch(t) ? l.vPassword : null;
  }

  String? fullName(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return l.vRequired;
    return t.length < 2 || t.length > 150 ? l.vFullName : null;
  }
}
