import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../../core/api/api_error.dart';
import '../../../core/format.dart';
import '../../../core/l10n.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/common.dart';
import '../../meters/meter_models.dart';
import '../../meters/meters_cubit.dart';
import '../../../core/json.dart';
import '../../readings/reading_models.dart';
import '../../readings/readings_api.dart';
import '../analytics_api.dart';
import '../analytics_models.dart';
import '../widgets/use_bars.dart';

/// Analytics tab: 05.1 Daily, 05.2 Monthly, 05.3 Yearly and 05.4 Compare, for the selected meter.
class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MetersCubit, MetersState>(
      builder: (context, s) {
        final meter = s.selected;
        if (meter == null) {
          if (s.loading) return const Center(child: CircularProgressIndicator());
          return Center(
            child: FilledButton(
              onPressed: () => context.push('/meters/add'),
              child: Text(context.l10n.addMeterTitle),
            ),
          );
        }
        return _AnalyticsView(key: ValueKey(meter.meterId), meter: meter);
      },
    );
  }
}

class _AnalyticsView extends StatefulWidget {
  const _AnalyticsView({super.key, required this.meter});
  final Meter meter;

  @override
  State<_AnalyticsView> createState() => _AnalyticsViewState();
}

class _AnalyticsViewState extends State<_AnalyticsView> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final now = DateTime.now();
    final name = widget.meter.displayName;
    final subtitles = [
      '$name · ${fmtDayRange(DateTime(now.year, now.month), now, lang)}',
      '$name · ${l.last12Months}',
      '$name · ${l.allYears}',
      '$name · ${l.compareTwoPeriods}',
    ];
    final id = widget.meter.meterId;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        children: [
          Text(
            l.tabAnalytics,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          Text(subtitles[_tab], style: const TextStyle(color: AppColors.textMuted, fontSize: 16)),
          const SizedBox(height: 20),
          SegmentedPicker<int>(
            options: {0: l.daily, 1: l.monthly, 2: l.yearly, 3: l.compare},
            selected: _tab,
            onChanged: (t) => setState(() => _tab = t),
          ),
          const SizedBox(height: 20),
          switch (_tab) {
            0 => _DailyTab(key: const ValueKey('d'), meterId: id),
            1 => _MonthlyTab(key: const ValueKey('m'), meterId: id),
            2 => _YearlyTab(key: const ValueKey('y'), meterId: id),
            _ => _CompareTab(key: const ValueKey('c'), meterId: id),
          },
        ],
      ),
    );
  }
}

/// "1–15 December", or "28 Nov – 3 Dec" across months.
String fmtDayRange(DateTime from, DateTime to, String lang, {bool short = false}) {
  final pattern = short ? 'MMM' : 'MMMM';
  if (from.year == to.year && from.month == to.month) {
    final month = latinDigits(DateFormat(pattern, lang).format(to));
    return from.day == to.day ? '${to.day} $month' : '${from.day}–${to.day} $month';
  }
  final f = DateFormat('d $pattern', lang);
  return latinDigits('${f.format(from)} – ${f.format(to)}');
}

/// Loads data once, shows a spinner, an error with Try again, or the content.
class _Async<T> extends StatefulWidget {
  const _Async({super.key, required this.load, required this.builder, this.errorBuilder});
  final Future<T> Function() load;
  final Widget Function(BuildContext, T) builder;

  /// Return a widget to show a known error (e.g. NOT_ENOUGH_DATA) in place of the error view.
  final Widget? Function(BuildContext, Object)? errorBuilder;

  @override
  State<_Async<T>> createState() => _AsyncState<T>();
}

class _AsyncState<T> extends State<_Async<T>> {
  T? _data;
  Object? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final d = await widget.load();
      if (mounted) {
        setState(() {
          _data = d;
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
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.all(60),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) {
      return widget.errorBuilder?.call(context, _error!) ??
          SizedBox(
            height: 400,
            child: ErrorView(error: _error!, onRetry: _run),
          );
    }
    return widget.builder(context, _data as T);
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.title, required this.value, required this.unit, this.note});
  final String title, value, unit;
  final String? note;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(color: AppColors.textMuted, fontSize: 16)),
        const SizedBox(height: 6),
        ValueUnit(value, unit, size: 24),
        if (note != null) Text(note!, style: const TextStyle(color: AppColors.textMuted, fontSize: 14)),
      ],
    ),
  );
}

Widget _twoCards(Widget a, Widget b) => IntrinsicHeight(
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(child: a),
      const SizedBox(width: 14),
      Expanded(child: b),
    ],
  ),
);

Widget _noData(BuildContext context) => AppCard(
  child: Text(context.l10n.noUseYet, style: const TextStyle(color: AppColors.textMuted, fontSize: 16)),
);

// ---------------------------------------------------------------- 05.1 Daily

class _DailyData {
  _DailyData(this.chart, this.readingCount);
  final ChartData chart;
  final int readingCount;
}

class _DailyTab extends StatelessWidget {
  const _DailyTab({super.key, required this.meterId});
  final int meterId;

  Future<_DailyData> _load(BuildContext context) async {
    final api = context.read<AnalyticsApi>();
    final readings = context.read<ReadingsApi>();
    final now = DateTime.now();
    final first = DateTime(now.year, now.month);
    final results = await Future.wait<Object>([
      api.chart(meterId, 'daily', from: first, to: now),
      api.dailyThisMonth(meterId),
      readings.readings(meterId, from: first, to: now),
    ]);
    final chart = results[0] as ChartData;
    // The chart has no isInterpolated: take it from consumption/daily.
    final spread = {
      for (final d in results[1] as List<DailyKwh>)
        if (d.isInterpolated) apiDate(d.day),
    };
    for (final p in chart.points) {
      p.isInterpolated = spread.contains(apiDate(p.periodStart));
    }
    return _DailyData(chart, (results[2] as Paged<Reading>).totalCount);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    return _Async<_DailyData>(
      load: () => _load(context),
      builder: (context, d) {
        final points = d.chart.points;
        final complete = points.where((p) => p.kwh != null && !p.isPartial).toList();
        final avg = complete.isEmpty
            ? null
            : complete.map((p) => p.kwh!).reduce((a, b) => a + b) / complete.length;
        final top = d.chart.highest;
        final last = points.length;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ValueUnit(fmtKwh(d.chart.totalKwh), l.unitKwh, size: 46),
            const SizedBox(height: 14),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  UseBars(
                    data: d.chart,
                    label: (p) => '${p.periodStart.day}',
                    showLabel: (i) => i == 0 || (i + 1) % 5 == 0 || i == last - 1 && last % 5 > 2,
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: [
                      LegendItem(l.legendReading, kind: LegendKind.full),
                      LegendItem(l.legendSpread, kind: LegendKind.spread),
                      LegendItem(l.today, kind: LegendKind.partial),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _twoCards(
              _StatCard(
                title: l.averageDay,
                value: avg == null ? '–' : fmtKwh(avg),
                unit: l.unitKwh,
                note: complete.isEmpty
                    ? null
                    : fmtDayRange(complete.first.periodStart, complete.last.periodStart, lang),
              ),
              _StatCard(
                title: l.highestDay,
                value: top == null ? '–' : fmtKwh(top.kwh!),
                unit: l.unitKwh,
                note: top == null
                    ? null
                    : latinDigits(
                        DateFormat(lang == 'ar' ? 'EEEE d MMMM' : 'EEE d MMMM', lang).format(top.periodStart),
                      ),
              ),
            ),
            const SizedBox(height: 14),
            ListCard(
              icon: Icons.speed_rounded,
              title: l.readingHistory,
              subtitle: l.readingsThisMonth(d.readingCount),
              onTap: () => context.push('/meters/$meterId/readings'),
            ),
          ],
        );
      },
    );
  }
}

// -------------------------------------------------------------- 05.2 Monthly

class _MonthlyTab extends StatelessWidget {
  const _MonthlyTab({super.key, required this.meterId});
  final int meterId;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    String month(DateTime d) => latinDigits(DateFormat('MMM', lang).format(d));

    return _Async<ChartData>(
      load: () => context.read<AnalyticsApi>().chart(meterId, 'monthly'),
      builder: (context, c) {
        if (c.points.every((p) => p.kwh == null)) return _noData(context);
        final costs = c.points.where((p) => p.costJd != null);
        final cost = costs.fold<double>(0, (s, p) => s + p.costJd!);
        // Bill of some months: the highest and the last two.
        final top = c.highest;
        final shown = <ChartPoint>{
          ?top,
          ...c.points.where((p) => p.kwh != null).toList().reversed.take(2).toList().reversed,
        }.where((p) => p.kwh != null).toList()..sort((a, b) => a.periodStart.compareTo(b.periodStart));
        final n = c.points.length;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ValueUnit(fmtKwh(c.totalKwh), l.unitKwh, size: 46),
            const SizedBox(height: 14),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  UseBars(
                    data: c,
                    label: (p) => month(p.periodStart),
                    showLabel: (i) => i % 3 == 0 && i < n - 2 || i == n - 1,
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: [
                      LegendItem(l.fullMonth, kind: LegendKind.full),
                      LegendItem(l.highest, kind: LegendKind.highest),
                      LegendItem(l.notComplete, kind: LegendKind.partial),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _twoCards(
              _StatCard(
                title: l.averageMonth,
                value: c.averageKwh == null ? '–' : fmtKwh(c.averageKwh!),
                unit: l.unitKwh,
              ),
              _StatCard(title: l.cost12Months, value: costs.isEmpty ? '–' : fmtJd(cost), unit: l.unitJd),
            ),
            const SizedBox(height: 14),
            AppCard(
              child: Column(
                children: [
                  for (final p in shown)
                    _LineRow(
                      '${month(p.periodStart)} · ${fmtKwh(p.kwh!)} ${l.unitKwh}',
                      p.costJd == null ? '–' : '${fmtJd(p.costJd!)} ${l.unitJd}',
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Disclaimer(),
          ],
        );
      },
    );
  }
}

class _LineRow extends StatelessWidget {
  const _LineRow(this.label, this.value);
  final String label, value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      children: [
        Expanded(
          child: Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 16)),
        ),
        Text(
          value,
          textDirection: TextDirection.ltr,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}

// --------------------------------------------------------------- 05.3 Yearly

class _YearlyTab extends StatelessWidget {
  const _YearlyTab({super.key, required this.meterId});
  final int meterId;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return _Async<ChartData>(
      load: () => context.read<AnalyticsApi>().chart(meterId, 'yearly'),
      builder: (context, c) {
        if (c.points.every((p) => p.kwh == null)) return _noData(context);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ValueUnit(fmtKwh(c.totalKwh), l.unitKwh, size: 46),
            const SizedBox(height: 14),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  UseBars(data: c, label: (p) => '${p.periodStart.year}', showLabel: (_) => true),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: [
                      LegendItem(l.highest, kind: LegendKind.highest),
                      LegendItem(l.notComplete, kind: LegendKind.partial),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            AppCard(
              child: Column(
                children: [
                  for (final p in c.points.reversed)
                    _LineRow(
                      '${p.periodStart.year} · ${p.kwh == null ? '–' : fmtKwh(p.kwh!)} ${l.unitKwh}',
                      p.costJd == null ? '–' : '${fmtJd(p.costJd!)} ${l.unitJd}',
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Disclaimer(),
          ],
        );
      },
    );
  }
}

// -------------------------------------------------------------- 05.4 Compare

class _CompareTab extends StatefulWidget {
  const _CompareTab({super.key, required this.meterId});
  final int meterId;

  @override
  State<_CompareTab> createState() => _CompareTabState();
}

class _CompareTabState extends State<_CompareTab> {
  static const _presets = ['THIS_MONTH_VS_LAST_MONTH', 'THIS_MONTH_VS_SAME_MONTH_LAST_YEAR'];

  int _choice = 0; // 0, 1 = presets, 2 = picked dates
  DateTimeRange? _a, _b;
  int _version = 0; // changes the key of _Async, so it loads again

  Future<void> _pickDates() async {
    final l = context.l10n;
    final now = DateTime.now();
    final a = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: now,
      helpText: l.firstPeriod,
    );
    if (a == null || !mounted) return;
    final b = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: now,
      helpText: l.secondPeriod,
    );
    if (b == null) return;
    setState(() {
      _a = a;
      _b = b;
      _choice = 2;
      _version++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final api = context.read<AnalyticsApi>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ChoiceChips<int>(
          options: {0: l.lastMonthPreset, 1: l.sameMonthLastYear, 2: l.pickDates},
          selected: _choice,
          onChanged: (c) {
            if (c == null) return; // keep one chosen
            if (c == 2) {
              _pickDates();
              return;
            }
            setState(() {
              _choice = c;
              _version++;
            });
          },
        ),
        const SizedBox(height: 20),
        _Async<Compare>(
          key: ValueKey(_version),
          load: () => _choice == 2
              ? api.compare(widget.meterId, aFrom: _a!.start, aTo: _a!.end, bFrom: _b!.start, bTo: _b!.end)
              : api.compare(widget.meterId, preset: _presets[_choice]),
          errorBuilder: (context, e) => e is ApiError && e.code == 'NOT_ENOUGH_DATA'
              ? AppCard(
                  child: Text(
                    l.compareNotEnough,
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 16),
                  ),
                )
              : null,
          builder: (context, c) => _CompareResult(c: c, preset: _choice < 2),
        ),
      ],
    );
  }
}

class _CompareResult extends StatelessWidget {
  const _CompareResult({required this.c, required this.preset});
  final Compare c;
  final bool preset;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    String range(ComparePeriod p, {bool short = true}) => fmtDayRange(p.from, p.to, lang, short: short);
    final max = c.a.kwh > c.b.kwh ? c.a.kwh : c.b.kwh;

    final (icon, color, title) = switch (c.trend) {
      'UP' => (Icons.trending_up_rounded, AppColors.coral, l.kwhMore(fmtKwh(c.differenceKwh.abs()))),
      'DOWN' => (Icons.trending_down_rounded, AppColors.green, l.kwhLess(fmtKwh(c.differenceKwh.abs()))),
      _ => (Icons.trending_flat_rounded, AppColors.slate, l.aboutSame),
    };
    final pct = c.differencePercent?.abs().toStringAsFixed(2);

    Widget bar(ComparePeriod p, Color color) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text(range(p), style: const TextStyle(color: AppColors.textMuted, fontSize: 15)),
          ),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: FractionallySizedBox(
                widthFactor: max <= 0 ? 0.02 : (p.kwh / max).clamp(0.02, 1.0),
                child: Container(
                  height: 22,
                  decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(6)),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          ValueUnit(fmtKwh(p.kwh), l.unitKwh, size: 18),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppCard(child: Column(children: [bar(c.a, AppColors.amber), bar(c.b, AppColors.slate)])),
        const SizedBox(height: 14),
        AppCard(
          child: Row(
            children: [
              IconTile(icon, color: color),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                    if (pct != null && c.trend != 'SAME')
                      Text(
                        c.trend == 'UP'
                            ? l.percentAbove(pct, range(c.b, short: false))
                            : l.percentBelow(pct, range(c.b, short: false)),
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 15),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        AppCard(
          child: Column(
            children: [
              _TableRow('', range(c.a), range(c.b), header: true),
              _TableRow(
                l.cost,
                c.a.costJd == null ? '–' : fmtJd(c.a.costJd!),
                c.b.costJd == null ? '–' : fmtJd(c.b.costJd!),
              ),
              _TableRow(
                l.kwhADay,
                c.a.averageDailyKwh == null ? '–' : c.a.averageDailyKwh!.toStringAsFixed(3),
                c.b.averageDailyKwh == null ? '–' : c.b.averageDailyKwh!.toStringAsFixed(3),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (preset) Text(l.compareFairNote, style: const TextStyle(color: AppColors.textMuted, fontSize: 15)),
        if (!c.a.isComplete || !c.b.isComplete) ...[
          const SizedBox(height: 8),
          Text(l.compareIncomplete, style: const TextStyle(color: AppColors.amber, fontSize: 15)),
        ],
        const SizedBox(height: 20),
        const Disclaimer(),
      ],
    );
  }
}

class _TableRow extends StatelessWidget {
  const _TableRow(this.label, this.a, this.b, {this.header = false});
  final String label, a, b;
  final bool header;

  @override
  Widget build(BuildContext context) {
    final value = TextStyle(
      fontSize: header ? 15 : 17,
      fontWeight: header ? FontWeight.w500 : FontWeight.w700,
      color: header ? AppColors.textMuted : AppColors.text,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 16)),
          ),
          SizedBox(
            width: 90,
            child: Text(a, textAlign: TextAlign.end, style: value),
          ),
          SizedBox(
            width: 90,
            child: Text(b, textAlign: TextAlign.end, style: value),
          ),
        ],
      ),
    );
  }
}
