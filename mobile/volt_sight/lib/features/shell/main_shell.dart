import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../auth/auth_cubit.dart';
import '../meters/meters_cubit.dart';

/// Bottom navigation with the 5 tabs: Home, Analytics, Bill, Alerts, Profile.
/// Opens right after login, so this is where the user's meters are loaded.
class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  @override
  void initState() {
    super.initState();
    context.read<MetersCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final shell = widget.shell;
    return Scaffold(
      body: shell,
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.border))),
        child: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
          destinations: [
            NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home_rounded), label: l.tabHome),
            NavigationDestination(icon: const Icon(Icons.bar_chart_rounded), label: l.tabAnalytics),
            NavigationDestination(icon: const Icon(Icons.receipt_long_outlined), selectedIcon: const Icon(Icons.receipt_long_rounded), label: l.tabBill),
            NavigationDestination(icon: const Icon(Icons.notifications_none_rounded), selectedIcon: const Icon(Icons.notifications_rounded), label: l.tabAlerts),
            NavigationDestination(icon: const Icon(Icons.person_outline_rounded), selectedIcon: const Icon(Icons.person_rounded), label: l.tabProfile),
          ],
        ),
      ),
    );
  }
}

/// Temporary tab content until the real screens are built in later phases.
class PlaceholderTab extends StatelessWidget {
  const PlaceholderTab({super.key, required this.title, this.showSignOut = false});
  final String title;
  final bool showSignOut;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final user = context.watch<AuthCubit>().user;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
            if (user != null)
              Text('${user.fullName} · ${user.email}',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 15)),
            const Spacer(),
            Center(child: Text(l.comingSoon, style: const TextStyle(color: AppColors.textMuted))),
            const Spacer(),
            if (showSignOut)
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: AppColors.coral),
                onPressed: () => context.read<AuthCubit>().logout(),
                icon: const Icon(Icons.logout_rounded),
                label: Text(l.signOut),
              ),
          ],
        ),
      ),
    );
  }
}
