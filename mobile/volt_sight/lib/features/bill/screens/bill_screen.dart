import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_error.dart';
import '../../../core/format.dart';
import '../../../core/l10n.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/common.dart';
import '../../home/dashboard_model.dart';
import '../../meters/meter_models.dart';
import '../../meters/meters_cubit.dart';
import '../bill_api.dart';
import '../bill_models.dart';
import '../bill_widgets.dart';
import '../tier_bar.dart';

/// Bill tab: 06.1 Bill this month, for the selected meter.
class BillScreen extends StatelessWidget {
  const BillScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MetersCubit, MetersState>(
      builder: (context, s) {
        final meter = s.selected;
        if (meter == null) {
          if (s.loading) return const Center(child: CircularProgressIndicator());
          return _NoMeter();
        }
        return _BillView(key: ValueKey(meter.meterId), meter: meter);
      },
    );
  }
}

class _NoMeter extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.receipt_long_outlined, size: 48, color: AppColors.amber),
            const SizedBox(height: 20),
            Text(l.addFirstMeterTitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 20),
            FilledButton(onPressed: () => context.push('/meters/add'), child: Text(l.addMeterTitle)),
          ],
        ),
      ),
    );
  }
}

class _BillView extends StatefulWidget {
  const _BillView({super.key, required this.meter});
  final Meter meter;

  @override
  State<_BillView> createState() => _BillViewState();
}

class _BillViewState extends State<_BillView> {
  BillEstimate? _bill;
  Dashboard? _dashboard;
  bool _noTariff = false;
  bool _loading = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final id = widget.meter.meterId;
    try {
      // The dashboard gives the forecast and last month for the links, in one call.
      final results = await Future.wait<Object?>([
        _currentBill(id),
        context.read<ApiClient>().get('/api/meters/$id/dashboard'),
      ]);
      if (!mounted) return;
      setState(() {
        _bill = results[0] as BillEstimate?;
        _noTariff = _bill == null;
        _dashboard = Dashboard.fromJson(results[1] as Map<String, dynamic>);
        _loading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = e;
        });
      }
    }
  }

  Future<BillEstimate?> _currentBill(int id) async {
    try {
      return await context.read<BillApi>().current(id);
    } on ApiError catch (e) {
      if (e.code == 'NO_ACTIVE_TARIFF') return null;
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final now = DateTime.now();
    final monthEnd = DateTime(now.year, now.month + 1, 0);
    final period = l.periodUntilToday(fmtDayMonth(DateTime(now.year, now.month), lang),
        fmtDayMonth(monthEnd, lang));

    final List<Widget> content;
    if (_bill == null && !_noTariff && _loading) {
      content = [const Padding(padding: EdgeInsets.all(80), child: Center(child: CircularProgressIndicator()))];
    } else if (_error != null && _dashboard == null) {
      content = [SizedBox(height: 420, child: ErrorView(error: _error!, onRetry: _load))];
    } else {
      content = [
        if (_bill != null) ...[
          _TotalCard(bill: _bill!),
          const SizedBox(height: 14),
          BillBreakdown(bill: _bill!),
        ] else
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.receipt_long_outlined, color: AppColors.amber),
                const SizedBox(height: 12),
                Text(l.noTariffTitle, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text(l.noTariffBody, style: const TextStyle(color: AppColors.textMuted, fontSize: 15)),
              ],
            ),
          ),
        const SizedBox(height: 14),
        _Links(meter: widget.meter, dashboard: _dashboard, monthEnd: monthEnd),
        if (_bill != null && _bill!.tariffName.isNotEmpty) ...[
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(l.tariffName(_bill!.tariffName),
                style: const TextStyle(color: AppColors.textMuted, fontSize: 15)),
          ),
        ],
      ];
    }

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          children: [
            BillTitle(
              title: l.billThisMonth,
              subtitle: period,
              categoryCode: widget.meter.categoryCode,
            ),
            const SizedBox(height: 20),
            ...content,
            const SizedBox(height: 20),
            const Disclaimer(),
          ],
        ),
      ),
    );
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({required this.bill});
  final BillEstimate bill;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final next = bill.nextTier;
    const muted = TextStyle(color: AppColors.textMuted, fontSize: 16);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ValueUnit(fmtJd(bill.totalJd), l.unitJd, size: 46),
          Text('${fmtKwh(bill.totalKwh)} ${l.unitKwh}', style: muted),
          const SizedBox(height: 14),
          TierBar(bill: bill),
          const SizedBox(height: 12),
          if (next != null)
            Text.rich(TextSpan(children: [
              TextSpan(
                  text: l.kwhLeft(fmtKwh(next.remainingKwh)),
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              TextSpan(
                  text: l.leftInTier(next.currentTierNo, next.nextRateFils.round()), style: muted),
            ]))
          else if (bill.totalKwh > 0)
            Text(l.highestTier, style: muted),
        ],
      ),
    );
  }
}

/// Forecast, past bills and calculator.
class _Links extends StatelessWidget {
  const _Links({required this.meter, required this.dashboard, required this.monthEnd});
  final Meter meter;
  final Dashboard? dashboard;
  final DateTime monthEnd;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final d = dashboard;
    final lastMonth = DateTime(DateTime.now().year, DateTime.now().month - 1);

    return Column(
      children: [
        ListCard(
          icon: Icons.trending_up_rounded,
          title: l.forecast,
          subtitle: d != null && d.hasForecast
              ? l.forecastBy('${fmtJd(d.predictedJd!)} ${l.unitJd}', fmtDayMonth(monthEnd, lang))
              : l.notEnoughForecast,
          // The forecast screen comes with Analytics.
          onTap: () => context.go('/analytics'),
        ),
        const SizedBox(height: 10),
        ListCard(
          icon: Icons.history_rounded,
          title: l.pastBills,
          subtitle: d != null && d.lastMonthJd != null
              ? '${fmtMonthYear(lastMonth, lang)}: ${fmtJd(d.lastMonthJd!)} ${l.unitJd}'
              : null,
          onTap: () => context.push('/meters/${meter.meterId}/bills'),
        ),
        const SizedBox(height: 10),
        ListCard(
          icon: Icons.calculate_outlined,
          title: l.billCalculator,
          subtitle: l.billCalculatorSub,
          onTap: () => context.push('/bill-calculator?category=${meter.categoryCode}'),
        ),
      ],
    );
  }
}
