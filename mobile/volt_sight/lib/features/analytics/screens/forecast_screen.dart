import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/api_error.dart';
import '../../../core/format.dart';
import '../../../core/l10n.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/common.dart';
import '../../bill/bill_api.dart';
import '../../bill/bill_models.dart';
import '../../bill/bill_widgets.dart';
import '../../meters/meters_cubit.dart';
import '../../meters/widgets/device_widgets.dart';
import '../analytics_api.dart';

/// 05.5 Month-end forecast, or 05.6 when there is not enough data yet.
class ForecastScreen extends StatefulWidget {
  const ForecastScreen({super.key, required this.meterId});
  final int meterId;

  @override
  State<ForecastScreen> createState() => _ForecastScreenState();
}

class _ForecastScreenState extends State<ForecastScreen> {
  Forecast? _forecast;
  BillEstimate? _bill; // the saved forecast bill, for the tiers
  int? _completeDays; // set when the API answers NOT_ENOUGH_DATA
  Object? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
      _completeDays = null;
    });
    final api = context.read<AnalyticsApi>();
    final bills = context.read<BillApi>();
    try {
      final f = await api.forecast(widget.meterId);
      final bill = f.billId == null ? null : await bills.bill(f.billId!);
      if (!mounted) return;
      setState(() {
        _forecast = f;
        _bill = bill;
        _loading = false;
      });
    } on ApiError catch (e) {
      if (e.code == 'NOT_ENOUGH_DATA') {
        // The error has no number of days, so count them: days before today with data.
        final days = await api.dailyThisMonth(widget.meterId).catchError((_) => <Never>[]);
        final today = DateTime.now();
        final count = days.where((d) => d.day.isBefore(DateTime(today.year, today.month, today.day))).length;
        if (mounted) {
          setState(() {
            _completeDays = count;
            _loading = false;
          });
        }
      } else if (mounted) {
        setState(() {
          _error = e;
          _loading = false;
        });
      }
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
    final f = _forecast;

    final List<Widget> content;
    String? subtitle;
    if (_loading) {
      content = [
        const Padding(
          padding: EdgeInsets.all(80),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    } else if (_completeDays != null) {
      content = [_NotEnough(meterId: widget.meterId, days: _completeDays!)];
    } else if (_error != null || f == null) {
      content = [
        SizedBox(
          height: 420,
          child: ErrorView(error: _error ?? l.errServer, onRetry: _load),
        ),
      ];
    } else {
      subtitle = l.basedOnDaysUntil(fmtDayMonth(f.asOf, lang));
      content = _cards(context, f, lang);
    }

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            children: [
              BackHeader(title: l.monthEndForecast, subtitle: subtitle),
              ...content,
              const SizedBox(height: 20),
              const Disclaimer(),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _cards(BuildContext context, Forecast f, String lang) {
    final l = context.l10n;
    final bill = _bill;
    const muted = TextStyle(color: AppColors.textMuted, fontSize: 15);

    // The tier the month is in now: the line of the forecast bill that holds the kWh used until now.
    int? nowTier;
    for (final line in bill?.lines ?? const <BillLine>[]) {
      if (f.monthToDateKwh >= line.fromKwh && (line.toKwh == null || f.monthToDateKwh < line.toKwh!)) {
        nowTier = line.tierNo;
      }
    }
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final stale = f.asOf.isBefore(DateTime(yesterday.year, yesterday.month, yesterday.day));
    final span = f.high.jd - f.low.jd;
    final pos = span <= 0 ? 0.5 : ((f.predicted.jd - f.low.jd) / span).clamp(0.0, 1.0);

    return [
      // asOf older than yesterday: the simulator stopped sending.
      if (stale) ...[DeviceBanner(meterId: widget.meterId, status: 'OFFLINE'), const SizedBox(height: 14)],
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.expectedBill, style: const TextStyle(color: AppColors.textMuted, fontSize: 16)),
            const SizedBox(height: 4),
            ValueUnit(fmtJd(f.predicted.jd), l.unitJd, size: 46),
            Text(l.kwhBy(fmtKwh(f.predicted.kwh), fmtDayMonth(f.periodEnd, lang)), style: muted),
            const SizedBox(height: 18),
            // The range, with a marker at the prediction.
            Directionality(
              textDirection: TextDirection.ltr,
              child: LayoutBuilder(
                builder: (context, c) => SizedBox(
                  height: 28,
                  child: Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      Container(
                        height: 10,
                        decoration: BoxDecoration(
                          color: AppColors.slateFill,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      Positioned(
                        left: (c.maxWidth - 10) * pos,
                        child: Container(
                          width: 10,
                          height: 28,
                          decoration: BoxDecoration(
                            color: AppColors.amber,
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _RangeEnd(fmtJd(f.low.jd), l.lowKwh(fmtKwh(f.low.kwh)), end: false)),
                Expanded(child: _RangeEnd(fmtJd(f.high.jd), l.highKwh(fmtKwh(f.high.kwh)), end: true)),
              ],
            ),
          ],
        ),
      ),
      if (nowTier != null && f.predicted.tierNo > nowTier) ...[
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.amber.withValues(alpha: 0.5)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.warning_amber_rounded, color: AppColors.amber),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l.mayEndInTier(f.predicted.tierNo, nowTier),
                  style: const TextStyle(color: AppColors.amber, fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ],
      if (bill != null) ...[
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 8, bottom: 8),
          child: Text(l.expectedPerTier, style: const TextStyle(color: AppColors.textMuted, fontSize: 16)),
        ),
        BillBreakdown(bill: bill),
      ],
      const SizedBox(height: 14),
      AppCard(
        child: Column(
          children: [
            InfoRow(l.usedUntilNow, '${fmtKwh(f.monthToDateKwh)} ${l.unitKwh}'),
            InfoRow(l.method, f.method == 'MODEL' ? l.methodModel : l.methodAverage),
          ],
        ),
      ),
      if (f.confidenceNote != null) ...[
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          // The note is English only, so Arabic uses our own text.
          child: Text(lang == 'ar' ? l.confidenceNote : f.confidenceNote!, style: muted),
        ),
      ],
    ];
  }
}

class _RangeEnd extends StatelessWidget {
  const _RangeEnd(this.value, this.label, {required this.end});
  final String value, label;
  final bool end;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: end ? CrossAxisAlignment.end : CrossAxisAlignment.start,
    children: [
      Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
      Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 14)),
    ],
  );
}

/// 05.6: fewer than 3 complete days this month. Readings come from the simulator,
/// so the only thing to do is wait, or check that the simulator is sending.
class _NotEnough extends StatelessWidget {
  const _NotEnough({required this.meterId, required this.days});
  final int meterId, days;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final meters = context.read<MetersCubit>().state.meters.where((m) => m.meterId == meterId);
    final status = meters.isEmpty ? 'ONLINE' : meters.first.deviceStatus;
    return Column(
      children: [
        if (status != 'ONLINE') ...[
          DeviceBanner(meterId: meterId, status: status),
          const SizedBox(height: 14),
        ],
        AppCard(
          child: Column(
            children: [
              const SizedBox(height: 8),
              const Icon(Icons.hourglass_empty_rounded, size: 44, color: AppColors.amber),
              const SizedBox(height: 16),
              Text(
                l.notEnoughForecastTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                l.notEnoughForecast,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textMuted, fontSize: 16),
              ),
              const SizedBox(height: 20),
              ValueUnit('${days.clamp(0, 3)} / 3', l.completeDays, size: 30),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ],
    );
  }
}
