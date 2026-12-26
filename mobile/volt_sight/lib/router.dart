import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'core/l10n.dart';
import 'features/alerts/alert_models.dart';
import 'features/alerts/screens/alert_rules_screen.dart';
import 'features/alerts/screens/alerts_screen.dart';
import 'features/alerts/screens/rule_form_screen.dart';
import 'features/appliances/appliance_models.dart';
import 'features/appliances/screens/appliance_form_screen.dart';
import 'features/appliances/screens/appliances_screen.dart';
import 'features/analytics/screens/analytics_screen.dart';
import 'features/analytics/screens/forecast_screen.dart';
import 'features/auth/auth_cubit.dart';
import 'features/auth/screens/forgot_password_screen.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/onboarding_screen.dart';
import 'features/auth/screens/privacy_screen.dart';
import 'features/auth/screens/register_screen.dart';
import 'features/auth/screens/reset_password_screen.dart';
import 'features/auth/screens/splash_screen.dart';
import 'features/bill/screens/bill_calculator_screen.dart';
import 'features/bill/screens/bill_details_screen.dart';
import 'features/bill/screens/bill_screen.dart';
import 'features/bill/screens/past_bills_screen.dart';
import 'features/home/home_screen.dart';
import 'features/meters/meter_models.dart';
import 'features/meters/meters_cubit.dart';
import 'features/meters/screens/device_screen.dart';
import 'features/meters/screens/household_screen.dart';
import 'features/meters/screens/meter_added_screen.dart';
import 'features/meters/screens/meter_form_screen.dart';
import 'features/meters/screens/my_meters_screen.dart';
import 'features/profile/screens/account_screens.dart';
import 'features/profile/screens/profile_screen.dart';
import 'features/readings/screens/demo_history_screen.dart';
import 'features/readings/screens/reading_history_screen.dart';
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

      // Meters (full-screen, without the bottom bar).
      GoRoute(path: '/meters', builder: (_, _) => const MyMetersScreen()),
      GoRoute(
        path: '/meters/add',
        builder: (_, state) => MeterFormScreen(demo: state.uri.queryParameters['demo'] == '1'),
      ),
      GoRoute(
        path: '/meters/added',
        builder: (_, state) => MeterAddedScreen(created: state.extra! as MeterCreated),
      ),
      GoRoute(
        path: '/meters/:id/edit',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          final meters = context.read<MetersCubit>().state.meters.where((m) => m.meterId == id);
          return meters.isEmpty ? const _NotFound() : MeterFormScreen(meter: meters.first);
        },
      ),
      GoRoute(
        path: '/meters/:id/household',
        builder: (_, state) => HouseholdScreen(meterId: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/meters/:id/device',
        builder: (_, state) => DeviceScreen(meterId: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/meters/:id/readings',
        builder: (_, state) => ReadingHistoryScreen(meterId: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/meters/:id/demo',
        builder: (_, state) => DemoHistoryScreen(meterId: int.parse(state.pathParameters['id']!)),
      ),

      GoRoute(
        path: '/meters/:id/forecast',
        builder: (_, state) => ForecastScreen(meterId: int.parse(state.pathParameters['id']!)),
      ),

      // Profile (full-screen).
      GoRoute(path: '/profile/details', builder: (_, _) => const PersonalDetailsScreen()),
      GoRoute(path: '/profile/password', builder: (_, _) => const ChangePasswordScreen()),
      GoRoute(path: '/profile/delete', builder: (_, _) => const DeleteAccountScreen()),

      // Alert rules (full-screen).
      GoRoute(
        path: '/meters/:id/alert-rules',
        builder: (_, state) => AlertRulesScreen(meterId: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/meters/:id/alert-rules/add',
        builder: (_, state) => RuleFormScreen(
          meterId: int.parse(state.pathParameters['id']!),
          types: state.extra as List<String>? ?? ruleTypes,
        ),
      ),
      GoRoute(
        path: '/alert-rules/edit',
        builder: (_, state) => RuleFormScreen(rule: state.extra! as AlertRule),
      ),

      // Appliances (full-screen).
      GoRoute(
        path: '/meters/:id/appliances',
        builder: (_, state) => AppliancesScreen(meterId: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/meters/:id/appliances/add',
        builder: (_, state) => ApplianceFormScreen(meterId: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/appliances/details',
        builder: (_, state) => ApplianceDetailsScreen(appliance: state.extra! as Appliance),
      ),
      GoRoute(
        path: '/appliances/edit',
        builder: (_, state) => ApplianceFormScreen(appliance: state.extra! as Appliance),
      ),

      // Bills (full-screen).
      GoRoute(
        path: '/meters/:id/bills',
        builder: (_, state) => PastBillsScreen(meterId: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/bills/:billId',
        builder: (_, state) => BillDetailsScreen(billId: int.parse(state.pathParameters['billId']!)),
      ),
      GoRoute(
        path: '/bill-calculator',
        builder: (_, state) =>
            BillCalculatorScreen(categoryCode: state.uri.queryParameters['category']),
      ),

      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => MainShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/analytics', builder: (_, _) => const AnalyticsScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/bill', builder: (_, _) => const BillScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/alerts', builder: (_, _) => const AlertsScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen()),
          ]),
        ],
      ),
    ],
  );
}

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

/// Shown if a meter link points to a meter that no longer exists.
class _NotFound extends StatelessWidget {
  const _NotFound();

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(context.l10n.errMeterNotFound)),
      );
}
