import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'core/l10n.dart';
import 'features/auth/auth_cubit.dart';
import 'features/auth/screens/forgot_password_screen.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/onboarding_screen.dart';
import 'features/auth/screens/privacy_screen.dart';
import 'features/auth/screens/register_screen.dart';
import 'features/auth/screens/reset_password_screen.dart';
import 'features/auth/screens/splash_screen.dart';
import 'features/shell/main_shell.dart';

/// Screens you can open without being logged in.
const _publicRoutes = {
  '/onboarding',
  '/login',
  '/register',
  '/privacy',
  '/forgot-password',
  '/reset-password',
};

GoRouter buildRouter(AuthCubit auth) {
  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: _StreamListenable(auth.stream),
    redirect: (context, state) {
      final location = state.matchedLocation;
      final s = auth.state;
      switch (s) {
        case AuthUnknown():
          return location == '/splash' ? null : '/splash';
        case Unauthenticated():
          if (_publicRoutes.contains(location)) return null;
          return s.onboardingDone ? '/login' : '/onboarding';
        case Authenticated():
          if (location == '/splash' || _publicRoutes.contains(location)) return '/home';
          return null;
      }
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, _) => const RegisterScreen()),
      GoRoute(path: '/privacy', builder: (_, _) => const PrivacyScreen()),
      GoRoute(
        path: '/forgot-password',
        builder: (_, state) => ForgotPasswordScreen(initialEmail: state.extra as String?),
      ),
      GoRoute(path: '/reset-password', builder: (_, _) => const ResetPasswordScreen()),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => MainShell(shell: shell),
        branches: [
          _tab('/home', (c) => c.l10n.tabHome),
          _tab('/analytics', (c) => c.l10n.tabAnalytics),
          _tab('/bill', (c) => c.l10n.tabBill),
          _tab('/alerts', (c) => c.l10n.tabAlerts),
          _tab('/profile', (c) => c.l10n.tabProfile, signOut: true),
        ],
      ),
    ],
  );
}

StatefulShellBranch _tab(String path, String Function(BuildContext) title, {bool signOut = false}) =>
    StatefulShellBranch(routes: [
      GoRoute(
        path: path,
        builder: (context, _) => PlaceholderTab(title: title(context), showSignOut: signOut),
      ),
    ]);

/// Lets go_router re-run `redirect` whenever the auth state changes.
class _StreamListenable extends ChangeNotifier {
  _StreamListenable(Stream<dynamic> stream) {
    _sub = stream.listen((_) => notifyListeners());
  }
  late final StreamSubscription<dynamic> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
