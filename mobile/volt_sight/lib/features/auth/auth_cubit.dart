import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/api/api_client.dart';
import '../../core/storage.dart';
import '../settings/locale_cubit.dart';
import 'auth_api.dart';
import 'auth_models.dart';

sealed class AuthState {
  const AuthState();
}

/// Still reading the saved session (splash screen).
class AuthUnknown extends AuthState {
  const AuthUnknown();
}

class Authenticated extends AuthState {
  const Authenticated(this.user);
  final UserProfile user;
}

class Unauthenticated extends AuthState {
  const Unauthenticated({required this.onboardingDone, this.email, this.sessionEnded = false});

  final bool onboardingDone;

  /// Last used email, to fill in the login form.
  final String? email;

  /// True when we got here because the token expired or was rejected (screen 10.4).
  final bool sessionEnded;
}

/// Holds who is logged in. Screens call its methods; errors are thrown as ApiError.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required ApiClient api,
    required AppStorage storage,
    required LocaleCubit locale,
  })  : _authApi = AuthApi(api),
        _storage = storage,
        _locale = locale,
        super(const AuthUnknown()) {
    api.onUnauthorized = sessionExpired;
  }

  final AuthApi _authApi;
  final AppStorage _storage;
  final LocaleCubit _locale;

  UserProfile? get user => switch (state) { Authenticated(:final user) => user, _ => null };

  /// Called once at start-up from the splash screen.
  Future<void> start() async {
    final token = await _storage.readToken();
    final expiresAt = await _storage.readExpiresAt();
    final userJson = await _storage.readUser();
    final stillValid = token != null &&
        expiresAt != null &&
        userJson != null &&
        expiresAt.isAfter(DateTime.now().add(const Duration(minutes: 1)));

    if (stillValid) {
      emit(Authenticated(UserProfile.fromJson(userJson)));
    } else {
      if (token != null) await _storage.clearSession();
      emit(Unauthenticated(
        onboardingDone: await _storage.readOnboardingDone(),
        email: await _storage.readLastEmail(),
        sessionEnded: token != null,
      ));
    }
  }

  Future<void> finishOnboarding() async {
    await _storage.setOnboardingDone();
    emit(Unauthenticated(onboardingDone: true, email: await _storage.readLastEmail()));
  }

  Future<void> login(String email, String password) async {
    await _signedIn(await _authApi.login(email.trim(), password));
  }

  Future<void> register({
    required String fullName,
    required String email,
    required String mobile,
    required String password,
    required String language,
    required bool acceptPrivacyNotice,
  }) async {
    await _signedIn(await _authApi.register(
      fullName: fullName.trim(),
      email: email.trim(),
      mobile: mobile.trim(),
      password: password,
      language: language,
      acceptPrivacyNotice: acceptPrivacyNotice,
    ));
  }

  Future<void> forgotPassword(String email) => _authApi.forgotPassword(email.trim());

  Future<void> resetPassword(String code, String newPassword) =>
      _authApi.resetPassword(code.trim(), newPassword);

  Future<void> _signedIn(AuthResponse r) async {
    await _storage.saveSession(r.accessToken, r.expiresAt, r.user.toJson());
    await _storage.setOnboardingDone();
    await _locale.set(r.user.language);
    // Push (PUT /api/devices) is not used yet: alerts are shown in the app's list.
    emit(Authenticated(r.user));
  }

  /// Saves the user's details (02.2). The language of the app follows the profile.
  Future<void> saveProfile(String fullName, String mobile, String language) async =>
      updateUser(await _authApi.updateMe(fullName.trim(), mobile.trim(), language));

  Future<void> updateUser(UserProfile u) async {
    await _storage.saveUser(u.toJson());
    await _locale.set(u.language);
    emit(Authenticated(u));
  }

  Future<void> changePassword(String current, String newPassword) =>
      _authApi.changePassword(current, newPassword);

  /// Deletes the account and all its data (02.5), then signs out.
  Future<void> deleteAccount(String password) async {
    await _authApi.deleteMe(password);
    await accountDeleted();
  }

  Future<void> logout() async {
    // No push device to unregister yet (DELETE /api/devices/{fcmToken} would come first).
    try {
      await _authApi.logout();
    } catch (_) {
      // Logging out locally is enough if the server can't be reached.
    }
    await _signedOut(sessionEnded: false);
  }

  /// Token expired or was rejected (401 outside login).
  void sessionExpired() {
    if (state is Authenticated) _signedOut(sessionEnded: true);
  }

  /// Account was deleted: the token is already revoked on the server.
  Future<void> accountDeleted() => _signedOut(sessionEnded: false);

  Future<void> _signedOut({required bool sessionEnded}) async {
    await _storage.clearSession();
    emit(Unauthenticated(
      onboardingDone: true,
      email: await _storage.readLastEmail(),
      sessionEnded: sessionEnded,
    ));
  }
}
