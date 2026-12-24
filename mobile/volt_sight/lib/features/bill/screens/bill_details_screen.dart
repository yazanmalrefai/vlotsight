import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/format.dart';
import '../../../core/l10n.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/common.dart';
import '../../meters/meters_cubit.dart';
import '../bill_api.dart';
import '../bill_models.dart';
import '../bill_widgets.dart';
import '../tier_bar.dart';

/// 06.3 Bill details: one bill step by step (FR-14, FR-15).
class BillDetailsScreen extends StatefulWidget {
  const BillDetailsScreen({super.key, required this.billId});
  final int billId;

  @override
  State<BillDetailsScreen> createState() => _BillDetailsScreenState();
}

class _BillDetailsScreenState extends State<BillDetailsScreen> {
  BillEstimate? _bill;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final bill = await context.read<BillApi>().bill(widget.billId);
      if (mounted) setState(() => _bill = bill);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final bill = _bill;

    if (bill == null) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const Padding(padding: EdgeInsets.fromLTRB(24, 16, 24, 0), child: BackHeader(title: '')),
              Expanded(
                child: _error != null
                    ? ErrorView(error: _error!, onRetry: _load)
                    : const Center(child: CircularProgressIndicator()),
              ),
            ],
          ),
        ),
      );
    }

    final meters = context.read<MetersCubit>().state.meters.where((m) => m.meterId == bill.meterId);
    final today = DateTime.now();
    final state = bill.isProjection
        ? l.billForecast
        : (bill.periodEnd.isBefore(DateTime(today.year, today.month, today.day))
            ? l.completeMonth
            : l.untilToday);
    final subtitle = meters.isEmpty ? state : '${meters.first.displayName} · $state';

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: BackHeader(title: fmtMonthYear(bill.periodStart, lang), subtitle: subtitle),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: CategoryBadge(bill.categoryCode),
                ),
              ],
            ),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.total, style: const TextStyle(color: AppColors.textMuted, fontSize: 16)),
                  const SizedBox(height: 4),
                  ValueUnit(fmtJd(bill.totalJd), l.unitJd, size: 46),
                  Text('${fmtKwh(bill.totalKwh)} ${l.unitKwh}',
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 16)),
                  const SizedBox(height: 14),
                  TierBar(bill: bill),
                ],
              ),
            ),
            const SizedBox(height: 14),
            BillBreakdown(bill: bill),
            const SizedBox(height: 14),
            AppCard(
              child: Column(
                children: [
                  // Only subsidized meters have a non-subsidized price and a ceiling.
                  if (bill.ceilingNonSubsidizedJd != null) ...[
                    InfoRow(l.withoutSubsidy, '${fmtJd(bill.ceilingNonSubsidizedJd!)} ${l.unitJd}'),
                    InfoRow(l.priceCeiling, bill.ceilingApplied ? l.ceilingApplied : l.ceilingNotReached),
                  ],
                  InfoRow(l.tariff, bill.tariffName),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Disclaimer(),
          ],
        ),
      ),
    );
  }
}
