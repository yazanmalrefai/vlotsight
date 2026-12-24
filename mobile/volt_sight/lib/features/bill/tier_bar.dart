import 'package:flutter/material.dart';

import '../../core/l10n.dart';
import '../../core/theme.dart';
import 'bill_models.dart';

/// The segmented price-tier bar ("Tier 1 · 50 fils | Tier 2 · 100 | ...").
///
/// The API does not send the full tariff table to users, so the segments are
/// built from the tiers used this month (`lines`) plus the next tier (`nextTier`).
/// The bar fills from the start side, so in Arabic it fills right to left.
class TierBar extends StatelessWidget {
  const TierBar({super.key, required this.bill});
  final BillEstimate bill;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final segments = <({int tier, double? rate, double fill})>[];

    for (final line in bill.lines) {
      final size = line.toKwh == null ? null : line.toKwh! - line.fromKwh;
      final fill = size == null || size <= 0 ? 1.0 : (line.kwh / size).clamp(0.0, 1.0);
      segments.add((tier: line.tierNo, rate: line.rateFils, fill: fill));
    }
    final next = bill.nextTier;
    if (next != null) {
      // No use yet this month: show the current (empty) tier too.
      if (segments.isEmpty) {
        segments.add((tier: next.currentTierNo, rate: null, fill: 0.0));
      }
      segments.add((tier: next.nextTierNo, rate: next.nextRateFils, fill: 0.0));
    }
    if (segments.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (var i = 0; i < segments.length; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: segments[i].fill,
                    minHeight: 10,
                    backgroundColor: AppColors.border,
                    color: AppColors.amber,
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            for (var i = 0; i < segments.length; i++)
              Expanded(
                child: Text(
                  segments[i].rate == null
                      ? l.tierOnly(segments[i].tier)
                      : l.tierRate(
                          segments[i].tier,
                          i == 0
                              ? '${segments[i].rate!.round()} ${l.unitFils}'
                              : '${segments[i].rate!.round()}',
                        ),
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
