import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import 'alert_models.dart';

/// Icon of an alert or rule type. Unknown types get a bell.
IconData alertIcon(String type) => switch (type) {
      'BUDGET_JD' || 'BUDGET_FORECAST' => Icons.account_balance_wallet_outlined,
      'TIER_WARNING' => Icons.layers_outlined,
      'ABOVE_FORECAST' => Icons.trending_up_rounded,
      'KWH_LIMIT' => Icons.speed_rounded,
      _ => Icons.notifications_none_rounded,
    };

String ruleName(AppLocalizations l, String type) => switch (type) {
      'BUDGET_JD' => l.ruleBudget,
      'TIER_WARNING' => l.ruleTier,
      'ABOVE_FORECAST' => l.ruleAboveForecast,
      'KWH_LIMIT' => l.ruleKwhLimit,
      _ => type,
    };

/// What the rule does, e.g. "12 JD" or "20 kWh before the tier".
String ruleSummary(AppLocalizations l, AlertRule r) {
  final v = r.thresholdValue == null ? '' : fmtKwhExact(r.thresholdValue!);
  final text = switch (r.ruleType) {
    'BUDGET_JD' => '$v ${l.unitJd}',
    'TIER_WARNING' => l.kwhBeforeTier(v),
    'ABOVE_FORECAST' => l.fromDay11,
    'KWH_LIMIT' => '$v ${l.unitKwh}',
    _ => v,
  };
  return r.isActive ? text : '$text · ${l.paused}';
}

/// Unit of the limit field for a rule type (null: no limit).
String? ruleUnit(AppLocalizations l, String type) => switch (type) {
      'BUDGET_JD' => l.unitJd,
      'TIER_WARNING' || 'KWH_LIMIT' => l.unitKwh,
      _ => null,
    };

/// "2m", "1h", "3d", or a date for older ones.
String timeAgo(AppLocalizations l, DateTime t, String lang) {
  final d = DateTime.now().difference(t);
  if (d.inMinutes < 1) return l.justNow;
  if (d.inMinutes < 60) return l.minutesAgo(d.inMinutes);
  if (d.inHours < 24) return l.hoursAgo(d.inHours);
  if (d.inDays < 7) return l.daysAgo(d.inDays);
  return fmtDayMonth(t, lang);
}

/// Icon tile in amber for new (unread) items, slate otherwise.
class AlertIconTile extends StatelessWidget {
  const AlertIconTile(this.type, {super.key, this.highlight = false});
  final String type;
  final bool highlight;

  @override
  Widget build(BuildContext context) => Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: highlight ? AppColors.amber.withValues(alpha: 0.15) : AppColors.cardRaised,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(alertIcon(type), color: highlight ? AppColors.amber : AppColors.slate),
      );
}
