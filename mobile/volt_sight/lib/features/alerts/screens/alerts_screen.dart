import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/format.dart';
import '../../../core/l10n.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/common.dart';
import '../../meters/meters_cubit.dart';
import '../alert_models.dart';
import '../alert_widgets.dart';
import '../alerts_api.dart';
import '../unread_cubit.dart';

/// Alerts tab: 08.1 Notifications (All / Unread) and 08.2 Alert history.
class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  int _tab = 0; // 0 all, 1 unread, 2 history
  int _version = 0; // changes the list's key, so it loads again

  Future<void> _markAllRead() async {
    try {
      await context.read<AlertsApi>().markAllRead();
      if (!mounted) return;
      context.read<UnreadCubit>().refresh();
      setState(() => _version++);
    } catch (e) {
      if (mounted) showSnack(context, errorText(context, e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final unread = context.watch<UnreadCubit>().state;
    final meter = context.watch<MetersCubit>().state.selected;

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.tabAlerts,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800)),
                      Text(unread > 0 ? l.newCount(unread) : l.noNew,
                          style: const TextStyle(color: AppColors.textMuted, fontSize: 16)),
                    ],
                  ),
                ),
                if (unread > 0 && _tab < 2)
                  TextButton(onPressed: _markAllRead, child: Text(l.markAllRead)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 14),
            child: SegmentedPicker<int>(
              options: {0: l.all, 1: l.unread, 2: l.history},
              selected: _tab,
              onChanged: (t) => setState(() => _tab = t),
            ),
          ),
          Expanded(
            child: _tab == 2
                ? const _HistoryList()
                : _NotificationList(
                    key: ValueKey('$_tab-$_version'),
                    unreadOnly: _tab == 1,
                    footer: meter == null
                        ? null
                        : ListCard(
                            icon: Icons.tune_rounded,
                            title: l.alertRules,
                            subtitle: l.alertRulesSub,
                            onTap: () => context.push('/meters/${meter.meterId}/alert-rules'),
                          ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Loads pages of 50 with "Load more"; pull to refresh.
class _NotificationList extends StatefulWidget {
  const _NotificationList({super.key, required this.unreadOnly, this.footer});
  final bool unreadOnly;
  final Widget? footer;

  @override
  State<_NotificationList> createState() => _NotificationListState();
}

class _NotificationListState extends State<_NotificationList> {
  final _items = <AppNotification>[];
  int _page = 1;
  bool _hasMore = false, _loading = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load(reset: true);
  }

  Future<void> _load({required bool reset}) async {
    if (reset) _page = 1;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final p = await context.read<AlertsApi>().notifications(unreadOnly: widget.unreadOnly, page: _page);
      if (!mounted) return;
      setState(() {
        if (reset) _items.clear();
        _items.addAll(p.items);
        _hasMore = p.hasMore;
        _page++;
        _loading = false;
      });
      if (reset) context.read<UnreadCubit>().refresh();
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e;
          _loading = false;
        });
      }
    }
  }

  /// Marks it read and opens the Home of its meter (08.1).
  Future<void> _open(AppNotification n) async {
    final meters = context.read<MetersCubit>();
    final unread = context.read<UnreadCubit>();
    if (!n.isRead) {
      try {
        await context.read<AlertsApi>().markRead(n.notificationId);
        unread.refresh();
      } catch (_) {} // still open the meter
    }
    if (meters.state.meters.any((m) => m.meterId == n.meterId)) await meters.select(n.meterId);
    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;

    if (_items.isEmpty && _loading) return const Center(child: CircularProgressIndicator());
    if (_items.isEmpty && _error != null) {
      return ErrorView(error: _error!, onRetry: () => _load(reset: true));
    }

    return RefreshIndicator(
      onRefresh: () => _load(reset: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        children: [
          if (_items.isEmpty)
            AppCard(
              child: Column(
                children: [
                  const Icon(Icons.notifications_none_rounded, size: 40, color: AppColors.textMuted),
                  const SizedBox(height: 12),
                  Text(widget.unreadOnly ? l.noUnread : l.noNotifications,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 16)),
                ],
              ),
            )
          else
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Column(
                children: [
                  for (var i = 0; i < _items.length; i++) ...[
                    if (i > 0) const Divider(height: 1, color: AppColors.border),
                    _NotificationTile(n: _items[i], lang: lang, onTap: () => _open(_items[i])),
                  ],
                ],
              ),
            ),
          if (_hasMore)
            _loading
                ? const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator()))
                : TextButton(onPressed: () => _load(reset: false), child: Text(l.loadMore)),
          if (widget.footer != null) ...[const SizedBox(height: 14), widget.footer!],
        ],
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.n, required this.lang, required this.onTap});
  final AppNotification n;
  final String lang;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            AlertIconTile(n.alertType, highlight: !n.isRead),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(n.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  if (n.body.isNotEmpty)
                    Text(n.body, style: const TextStyle(color: AppColors.textMuted, fontSize: 14)),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(timeAgo(l, n.createdAt, lang),
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
                if (!n.isRead) ...[
                  const SizedBox(height: 6),
                  Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(color: AppColors.amber, shape: BoxShape.circle),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 08.2: the numbers behind each alert, for all meters or one.
class _HistoryList extends StatefulWidget {
  const _HistoryList();

  @override
  State<_HistoryList> createState() => _HistoryListState();
}

class _HistoryListState extends State<_HistoryList> {
  int? _meterId; // null = all meters
  final _items = <AlertItem>[];
  int _page = 1;
  bool _hasMore = false, _loading = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load(reset: true);
  }

  Future<void> _load({required bool reset}) async {
    if (reset) _page = 1;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final p = await context.read<AlertsApi>().alerts(meterId: _meterId, page: _page);
      if (!mounted) return;
      setState(() {
        if (reset) _items.clear();
        _items.addAll(p.items);
        _hasMore = p.hasMore;
        _page++;
        _loading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e;
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final meters = context.watch<MetersCubit>().state.meters;
    String meterName(int id) {
      final m = meters.where((m) => m.meterId == id);
      return m.isEmpty ? '' : m.first.displayName;
    }

    Widget list;
    if (_items.isEmpty && _loading) {
      list = const Padding(padding: EdgeInsets.all(60), child: Center(child: CircularProgressIndicator()));
    } else if (_items.isEmpty && _error != null) {
      list = SizedBox(height: 400, child: ErrorView(error: _error!, onRetry: () => _load(reset: true)));
    } else if (_items.isEmpty) {
      list = AppCard(
        child: Text(l.noAlerts, style: const TextStyle(color: AppColors.textMuted, fontSize: 16)),
      );
    } else {
      list = AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Column(
          children: [
            for (var i = 0; i < _items.length; i++) ...[
              if (i > 0) const Divider(height: 1, color: AppColors.border),
              _AlertTile(a: _items[i], meter: meterName(_items[i].meterId), lang: lang),
            ],
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _load(reset: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        children: [
          if (meters.length > 1) ...[
            ChoiceChips<int>(
              options: {0: l.allMeters, for (final m in meters) m.meterId: m.displayName},
              selected: _meterId ?? 0,
              onChanged: (id) {
                setState(() => _meterId = (id == null || id == 0) ? null : id);
                _load(reset: true);
              },
            ),
            const SizedBox(height: 14),
          ],
          list,
          if (_hasMore)
            _loading
                ? const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator()))
                : TextButton(onPressed: () => _load(reset: false), child: Text(l.loadMore)),
        ],
      ),
    );
  }
}

class _AlertTile extends StatelessWidget {
  const _AlertTile({required this.a, required this.meter, required this.lang});
  final AlertItem a;
  final String meter, lang;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    // JD for budget alerts, kWh for the others (contract 13.6).
    final money = a.alertType == 'BUDGET_JD' || a.alertType == 'BUDGET_FORECAST';
    String value(double v) => money ? '${fmtJd(v)} ${l.unitJd}' : '${fmtKwh(v)} ${l.unitKwh}';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AlertIconTile(a.alertType),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(a.message, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                if (a.observedValue != null)
                  Text(
                    a.expectedValue == null
                        ? l.measured(value(a.observedValue!))
                        : l.measuredVsLimit(value(a.observedValue!), value(a.expectedValue!)),
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 14),
                  ),
                Text(meter.isEmpty ? fmtDate(a.triggeredAt, lang) : '$meter · ${fmtDate(a.triggeredAt, lang)}',
                    style: const TextStyle(color: AppColors.textFaint, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
