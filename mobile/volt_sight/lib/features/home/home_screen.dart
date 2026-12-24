import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_client.dart';
import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../core/widgets/common.dart';
import '../auth/auth_cubit.dart';
import '../bill/tier_bar.dart';
import '../meters/meter_models.dart';
import '../meters/meters_cubit.dart';
import 'home_cubit.dart';

/// Home tab: 10.1 No meter yet, or 04.1 Home dashboard for the selected meter.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MetersCubit, MetersState>(
      builder: (context, s) {
        final meter = s.selected;
        if (meter == null) {
          if (s.loading) return const Center(child: CircularProgressIndicator());
          if (s.error != null) {
            return ErrorView(error: s.error!, onRetry: context.read<MetersCubit>().load);
          }
          return const _NoMeterView();
        }
        // A new HomeCubit for each meter.
        return BlocProvider(
          key: ValueKey(meter.meterId),
          create: (c) => HomeCubit(c.read<ApiClient>(), meter.meterId)..load(),
          child: _Dashboard(meter: meter),
        );
      },
    );
  }
}

String _greeting(BuildContext context) {
  final l = context.l10n;
  final name = context.read<AuthCubit>().user?.firstName ?? '';
  final h = DateTime.now().hour;
  return h < 12 ? l.goodMorning(name) : (h < 17 ? l.goodAfternoon(name) : l.goodEvening(name));
}

class _Header extends StatelessWidget {
  const _Header({this.meter});
  final Meter? meter;

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final date = fmtDate(DateTime.now(), lang);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_greeting(context),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
              Text(meter == null ? date : '$date · ${meter!.govName(lang)}',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 16)),
            ],
          ),
        ),
        if (meter != null) ...[
          const SizedBox(width: 12),
          // Meter switcher pill → My meters.
          Material(
            color: AppColors.card,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: const BorderSide(color: AppColors.border),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => context.push('/meters'),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.speed_rounded, size: 20),
                    const SizedBox(width: 8),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 110),
                      child: Text(meter!.displayName,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.keyboard_arrow_down_rounded, size: 22),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// 10.1 No meter yet.
class _NoMeterView extends StatelessWidget {
  const _NoMeterView();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const _Header(),
            const Spacer(),
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.card,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(Icons.speed_rounded, size: 48, color: AppColors.amber),
            ),
            const SizedBox(height: 28),
            Text(l.addFirstMeterTitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            Text(l.addFirstMeterBody,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textMuted, fontSize: 16, height: 1.4)),
            const SizedBox(height: 28),
            FilledButton(onPressed: () => context.push('/meters/add'), child: Text(l.addMeterTitle)),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => context.push('/meters/add?demo=1'),
              child: Text(l.tryDemoMeter),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}

/// 04.1 Home dashboard.
class _Dashboard extends StatelessWidget {
  const _Dashboard({required this.meter});
  final Meter meter;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SafeArea(
      child: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, s) {
          final cubit = context.read<HomeCubit>();
          final List<Widget> content;
          if (s.data != null) {
            content = _cards(context, s.data!);
          } else if (s.loading) {
            content = [const Padding(padding: EdgeInsets.all(80), child: Center(child: CircularProgressIndicator()))];
          } else if (s.noTariff) {
            content = [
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
            ];
          } else {
            content = [SizedBox(height: 420, child: ErrorView(error: s.error!, onRetry: cubit.load))];
          }

          return RefreshIndicator(
            onRefresh: cubit.load,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              children: [
                _Header(meter: meter),
                const SizedBox(height: 20),
                ...content,
                const SizedBox(height: 16),
                FilledButton.icon(
                  // Phase c: Add reading screen.
                  onPressed: () => showSnack(context, l.comingSoon),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(l.addReading),
                ),
                const SizedBox(height: 16),
                const Disclaimer(),
              ],
            ),
          );
        },
      ),
    );
  }

  List<Widget> _cards(BuildContext context, HomeData d) {
    final l = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final bill = d.bill;
    final next = bill.nextTier;
    final f = d.forecast;
    const muted = TextStyle(color: AppColors.textMuted, fontSize: 16);

    return [
      // Bill so far + tiers.
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.billSoFar, style: muted),
            const SizedBox(height: 4),
            ValueUnit(fmtJd(bill.totalJd), l.unitJd, size: 46),
            const SizedBox(height: 14),
            TierBar(bill: bill),
            const SizedBox(height: 12),
            if (next != null)
              Text.rich(TextSpan(children: [
                TextSpan(
                    text: l.kwhLeft(fmtKwh(next.remainingKwh)),
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                TextSpan(text: l.beforeRate('${next.nextRateFils.round()}'), style: muted),
              ]))
            else if (bill.lines.isNotEmpty)
              Text(l.highestTier, style: muted),
          ],
        ),
      ),
      const SizedBox(height: 14),
      // Today + last month.
      IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      d.latestDay == null || isToday(d.latestDay!.day)
                          ? l.today
                          : l.dayLabel(fmtDayMonth(d.latestDay!.day, lang)),
                      style: muted,
                    ),
                    const SizedBox(height: 6),
                    ValueUnit(fmtKwh(d.latestDay?.kwh ?? 0), l.unitKwh, size: 26),
                    const SizedBox(height: 4),
                    Text(l.kwhThisMonth(fmtKwh(bill.totalKwh)),
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 15)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: GestureDetector(
                onTap: () => context.go('/bill'),
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.lastMonth, style: muted),
                      const SizedBox(height: 6),
                      if (d.lastMonth == null)
                        Text(l.noDataYet, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))
                      else ...[
                        ValueUnit(fmtJd(d.lastMonth!.totalJd), l.unitJd, size: 26),
                        const SizedBox(height: 4),
                        Text('${fmtKwh(d.lastMonth!.totalKwh)} ${l.unitKwh}',
                            style: const TextStyle(color: AppColors.textMuted, fontSize: 15)),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      // Forecast.
      AppCard(
        child: f == null
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.monthEndForecast, style: muted),
                  const SizedBox(height: 6),
                  Text(l.notEnoughForecast, style: const TextStyle(fontSize: 15)),
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.monthEndForecast, style: muted),
                        const SizedBox(height: 6),
                        Text(
                          '${l.forecastRange(fmtJd(f.low.jd), fmtJd(f.high.jd))} ${l.unitJd}',
                          style: const TextStyle(color: AppColors.textMuted, fontSize: 15),
                        ),
                      ],
                    ),
                  ),
                  ValueUnit(fmtJd(f.predicted.jd), l.unitJd, size: 22),
                ],
              ),
      ),
      if (d.budgetJd != null && d.budgetJd! > 0) ...[
        const SizedBox(height: 14),
        _BudgetCard(spent: bill.totalJd, budget: d.budgetJd!, forecastJd: f?.predicted.jd),
      ],
    ];
  }
}

class _BudgetCard extends StatelessWidget {
  const _BudgetCard({required this.spent, required this.budget, this.forecastJd});
  final double spent, budget;
  final double? forecastJd;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final ratio = spent / budget;
    final over = (forecastJd ?? spent) - budget;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(l.budgetPercent((ratio * 100).round()),
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 16)),
              ),
              Text.rich(TextSpan(children: [
                TextSpan(
                    text: '${fmtJd(spent)} / ${fmtJd(budget)}',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                TextSpan(text: ' ${l.unitJd}', style: const TextStyle(color: AppColors.textMuted)),
              ])),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: ratio.clamp(0.0, 1.0),
              minHeight: 10,
              backgroundColor: AppColors.border,
              color: ratio >= 1 ? AppColors.coral : AppColors.slate,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            over > 0 ? l.budgetOver('${fmtJd(over)} ${l.unitJd}') : l.budgetOk,
            style: TextStyle(color: over > 0 ? AppColors.coral : AppColors.green, fontSize: 15),
          ),
        ],
      ),
    );
  }
}
