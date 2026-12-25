import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../alerts/alerts_api.dart';
import '../alerts/unread_cubit.dart';
import '../meters/meters_cubit.dart';

/// Bottom navigation with the 5 tabs: Home, Analytics, Bill, Alerts, Profile.
/// Opens right after login, so this is where the user's meters are loaded.
class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> with WidgetsBindingObserver {
  // Lives as long as the shell, so it starts at 0 for every login.
  late final _unread = UnreadCubit(context.read<AlertsApi>());

  @override
  void initState() {
    super.initState();
    context.read<MetersCubit>().load();
    _unread.refresh();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _unread.close();
    super.dispose();
  }

  /// Alerts arrive while the app is closed (no push yet), so check again when it comes back.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _unread.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final shell = widget.shell;
    return BlocProvider.value(
      value: _unread,
      child: Scaffold(
        body: shell,
        bottomNavigationBar: DecoratedBox(
          decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.border))),
          child: BlocBuilder<UnreadCubit, int>(
            builder: (context, unread) => NavigationBar(
              selectedIndex: shell.currentIndex,
              onDestinationSelected: (i) {
                _unread.refresh();
                shell.goBranch(i, initialLocation: i == shell.currentIndex);
              },
              destinations: [
                NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home_rounded), label: l.tabHome),
                NavigationDestination(icon: const Icon(Icons.bar_chart_rounded), label: l.tabAnalytics),
                NavigationDestination(icon: const Icon(Icons.receipt_long_outlined), selectedIcon: const Icon(Icons.receipt_long_rounded), label: l.tabBill),
                NavigationDestination(
                  icon: Badge(
                    isLabelVisible: unread > 0,
                    label: Text(unread > 99 ? '99+' : '$unread'),
                    backgroundColor: AppColors.amber,
                    textColor: Colors.black,
                    child: const Icon(Icons.notifications_none_rounded),
                  ),
                  selectedIcon: Badge(
                    isLabelVisible: unread > 0,
                    label: Text(unread > 99 ? '99+' : '$unread'),
                    backgroundColor: AppColors.amber,
                    textColor: Colors.black,
                    child: const Icon(Icons.notifications_rounded),
                  ),
                  label: l.tabAlerts,
                ),
                NavigationDestination(icon: const Icon(Icons.person_outline_rounded), selectedIcon: const Icon(Icons.person_rounded), label: l.tabProfile),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
