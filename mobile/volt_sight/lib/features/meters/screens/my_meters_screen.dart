import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/format.dart';
import '../../../core/l10n.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/common.dart';
import '../meter_models.dart';
import '../meters_cubit.dart';

/// 03.4 My meters. Tap to select, press and hold to edit.
class MyMetersScreen extends StatelessWidget {
  const MyMetersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<MetersCubit, MetersState>(
          builder: (context, s) => Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                child: BackHeader(title: l.myMeters, subtitle: l.metersCount(s.meters.length)),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                  children: [
                    for (final m in s.meters) ...[
                      _MeterCard(
                        meter: m,
                        selected: m.meterId == s.selected?.meterId,
                        onTap: () {
                          context.read<MetersCubit>().select(m.meterId);
                          context.pop();
                        },
                        onLongPress: () => context.push('/meters/${m.meterId}/edit'),
                      ),
                      const SizedBox(height: 14),
                    ],
                    if (s.meters.isNotEmpty)
                      Text(l.holdToEdit,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.textFaint, fontSize: 14)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                child: FilledButton(
                  onPressed: () => context.push('/meters/add'),
                  child: Text(l.addMeterTitle),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MeterCard extends StatelessWidget {
  const _MeterCard({
    required this.meter,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
  });

  final Meter meter;
  final bool selected;
  final VoidCallback onTap, onLongPress;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final m = meter;
    final lastReading = m.lastReadingKwh == null
        ? l.noReadingYet
        : '${fmtKwhExact(m.lastReadingKwh!)} ${l.unitKwh} · ${fmtDayMonth(m.lastReadingAt!, lang)}';

    return Material(
      color: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: selected ? AppColors.amber : AppColors.border, width: selected ? 1.5 : 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                children: [
                  IconTile(m.isSimulated ? Icons.science_outlined : Icons.home_outlined),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m.displayName,
                            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                        Text('${m.meterNumber} · ${m.companyCode} · ${m.govName(lang)}',
                            style: const TextStyle(color: AppColors.textMuted, fontSize: 15)),
                      ],
                    ),
                  ),
                  if (selected)
                    _Chip(l.selected, AppColors.amber)
                  else if (m.isSimulated)
                    _Chip(l.demo, AppColors.slate),
                ],
              ),
              const SizedBox(height: 16),
              _Row(l.category, categoryName(l, m.categoryCode)),
              const SizedBox(height: 8),
              _Row(l.lastReading, lastReading),
            ],
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);
  final String label, value;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 16))),
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        ],
      );
}

class _Chip extends StatelessWidget {
  const _Chip(this.text, this.color);
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w700)),
      );
}
