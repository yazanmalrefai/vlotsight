import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../core/widgets/common.dart';
import '../alerts/alert_widgets.dart';
import '../analytics/analytics_models.dart';
import '../analytics/widgets/use_bars.dart';
import '../appliances/appliance_models.dart';
import '../appliances/screens/appliances_screen.dart';
import '../meters/meter_models.dart';
import '../meters/widgets/device_widgets.dart';
import 'dashboard_model.dart';

const _muted = TextStyle(color: AppColors.textMuted, fontSize: 15);

/// "● Last reading · 5m": shows that the numbers are live from the meter.
class LastReadingLine extends StatelessWidget {
  const LastReadingLine({super.key, required this.at, required this.status});
  final DateTime at;
  final String status;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        StatusDot(status),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            '${l.lastReading} · ${timeAgo(l, at, lang)}',
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
        ),
      ],
    );
  }
}

/// "At your pace": when the next, dearer tier starts, from the average use of this month.
/// Hidden on the first day of the month (one day says too little) and when there is no next tier.
class PaceCard extends StatelessWidget {
  const PaceCard({super.key, required this.d});
  final Dashboard d;

  static bool shows(Dashboard d) => d.nextTier != null && d.monthDays >= 2 && d.monthKwh > 0;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final next = d.nextTier!;
    final avg = d.monthKwh / d.monthDays;
    final now = DateTime.now();
    final daysLeft = DateTime(now.year, now.month + 1, 0).day - now.day;
    final daysToNext = (next.remainingKwh / avg).ceil();
    final reaches = daysToNext <= daysLeft;
    final color = reaches ? AppColors.amber : AppColors.green;

    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconTile(reaches ? Icons.trending_up_rounded : Icons.verified_outlined, color: color),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.paceTitle(fmtKwh(avg)), style: _muted),
                const SizedBox(height: 4),
                Text(
                  reaches
                      ? l.paceReachTier(next.nextTierNo, daysToNext < 1 ? 1 : daysToNext,
                          '${next.nextRateFils.round()}')
                      : l.paceStayTier(next.currentTierNo),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The last 7 days as small bars. Opens the Analytics tab.
class WeekCard extends StatelessWidget {
  const WeekCard({super.key, required this.week});
  final ChartData week;

  static bool shows(ChartData? w) => w != null && w.points.any((p) => (p.kwh ?? 0) > 0);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final avg = week.averageKwh;
    return GestureDetector(
      onTap: () => context.go('/analytics'),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(l.lastSevenDays, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
                if (avg != null) Text(l.avgADay(fmtKwh(avg)), style: _muted),
                const SizedBox(width: 4),
                const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted, size: 20),
              ],
            ),
            const SizedBox(height: 12),
            UseBars(
              data: week,
              height: 120,
              label: (p) => '${p.periodStart.day}',
              showLabel: (_) => true,
            ),
          ],
        ),
      ),
    );
  }
}

/// The appliance that uses the most, or an invite to add appliances. Opens 07.1.
class TopApplianceCard extends StatelessWidget {
  const TopApplianceCard({super.key, required this.meterId, required this.appliances});
  final int meterId;
  final List<Appliance> appliances;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Appliance? top;
    for (final a in appliances) {
      if (top == null || a.estimatedMonthlyKwh > top.estimatedMonthlyKwh) top = a;
    }

    return GestureDetector(
      onTap: () => context.push('/meters/$meterId/appliances'),
      child: AppCard(
        child: Row(
          children: [
            IconTile(top == null ? Icons.power_outlined : applianceIcon(top.applianceType), color: AppColors.amber),
            const SizedBox(width: 14),
            Expanded(
              child: top == null
                  ? Text(l.addAppliancesHint, style: const TextStyle(fontSize: 15, height: 1.35))
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.usesTheMost, style: _muted),
                        const SizedBox(height: 2),
                        Text(applianceName(l, top.applianceType),
                            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                        Text(
                          top.shareOfMonthPercent == null
                              ? l.aboutKwhAMonth(fmtKwh(top.estimatedMonthlyKwh))
                              : '${l.aboutKwhAMonth(fmtKwh(top.estimatedMonthlyKwh))} · '
                                  '${top.shareOfMonthPercent!.round()}%',
                          style: _muted,
                        ),
                      ],
                    ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}

/// Shortcuts to the screens that are not tabs.
class QuickActions extends StatelessWidget {
  const QuickActions({super.key, required this.meter});
  final Meter meter;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final id = meter.meterId;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Action(Icons.history_rounded, l.qaReadings, () => context.push('/meters/$id/readings')),
        _Action(Icons.calculate_outlined, l.qaCalculator,
            () => context.push('/bill-calculator?category=${meter.categoryCode}')),
        _Action(Icons.power_outlined, l.appliances, () => context.push('/meters/$id/appliances')),
        _Action(Icons.router_outlined, l.qaDevice, () => context.push('/meters/$id/device')),
      ],
    );
  }
}

class _Action extends StatelessWidget {
  const _Action(this.icon, this.label, this.onTap);
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Icon(icon, color: AppColors.amber),
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      );
}
