import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Everything the app keeps on the phone, in secure storage.
class AppStorage {
  static const _token = 'access_token';
  static const _expiresAt = 'expires_at';
  static const _user = 'user';
  static const _lastEmail = 'last_email';
  static const _onboardingDone = 'onboarding_done';
  static const _language = 'language';
  static const _selectedMeter = 'selected_meter';

  final _s = const FlutterSecureStorage();

  // Token is read on every request, so keep it in memory too.
  String? _cachedToken;
  bool _tokenLoaded = false;

  Future<String?> readToken() async {
    if (!_tokenLoaded) {
      _cachedToken = await _s.read(key: _token);
      _tokenLoaded = true;
    }
    return _cachedToken;
  }

  Future<DateTime?> readExpiresAt() async {
    final v = await _s.read(key: _expiresAt);
    return v == null ? null : DateTime.tryParse(v);
  }

  Future<Map<String, dynamic>?> readUser() async {
    final v = await _s.read(key: _user);
    return v == null ? null : jsonDecode(v) as Map<String, dynamic>;
  }

  Future<void> saveSession(String token, DateTime expiresAt, Map<String, dynamic> user) async {
    _cachedToken = token;
    _tokenLoaded = true;
    await _s.write(key: _token, value: token);
    await _s.write(key: _expiresAt, value: expiresAt.toIso8601String());
    await saveUser(user);
  }

  Future<void> saveUser(Map<String, dynamic> user) async {
    await _s.write(key: _user, value: jsonEncode(user));
    await _s.write(key: _lastEmail, value: user['email'] as String?);
  }

  /// Removes the token and user, keeps the email, language and onboarding flag.
  Future<void> clearSession() async {
    _cachedToken = null;
    _tokenLoaded = true;
    await _s.delete(key: _token);
    await _s.delete(key: _expiresAt);
    await _s.delete(key: _user);
    await _s.delete(key: _selectedMeter);
  }

  Future<String?> readLastEmail() => _s.read(key: _lastEmail);

  Future<bool> readOnboardingDone() async => await _s.read(key: _onboardingDone) == 'true';
  Future<void> setOnboardingDone() => _s.write(key: _onboardingDone, value: 'true');

  Future<String?> readLanguage() => _s.read(key: _language);
  Future<void> saveLanguage(String lang) => _s.write(key: _language, value: lang);

  Future<int?> readSelectedMeter() async => int.tryParse(await _s.read(key: _selectedMeter) ?? '');
  Future<void> saveSelectedMeter(int meterId) => _s.write(key: _selectedMeter, value: '$meterId');
}
