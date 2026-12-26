import '../../core/api/api_client.dart';
import 'auth_models.dart';

/// Account endpoints (API-Contract §5).
class AuthApi {
  AuthApi(this._api);
  final ApiClient _api;

  Future<AuthResponse> login(String email, String password) async => AuthResponse.fromJson(
      await _api.post('/api/auth/login', body: {'email': email, 'password': password}));

  Future<AuthResponse> register({
    required String fullName,
    required String email,
    required String mobile,
    required String password,
    required String language,
    required bool acceptPrivacyNotice,
  }) async =>
      AuthResponse.fromJson(await _api.post('/api/auth/register', body: {
        'fullName': fullName,
        'email': email,
        'mobile': mobile,
        'password': password,
        'language': language,
        'acceptPrivacyNotice': acceptPrivacyNotice,
      }));

  Future<void> logout() => _api.post('/api/auth/logout');

  Future<void> forgotPassword(String email) =>
      _api.post('/api/auth/forgot-password', body: {'email': email});

  Future<void> resetPassword(String code, String newPassword) =>
      _api.post('/api/auth/reset-password', body: {'token': code, 'newPassword': newPassword});

  Future<UserProfile> me() async => UserProfile.fromJson(await _api.get('/api/users/me'));

  /// All three fields are required on every save; the email cannot change.
  Future<UserProfile> updateMe(String fullName, String mobile, String language) async =>
      UserProfile.fromJson(await _api.put('/api/users/me',
          body: {'fullName': fullName, 'mobile': mobile, 'language': language}));

  Future<void> changePassword(String current, String newPassword) => _api.post(
      '/api/users/me/change-password',
      body: {'currentPassword': current, 'newPassword': newPassword});

  /// DELETE with a body: the password confirms it.
  Future<void> deleteMe(String password) => _api.delete('/api/users/me', body: {'password': password});
}
