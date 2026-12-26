import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/api_error.dart';
import '../../../core/format.dart';
import '../../../core/l10n.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/common.dart';
import '../../meters/meters_cubit.dart';
import '../reading_models.dart';
import '../readings_api.dart';

/// 04.7 Demo readings: fills up to a year of past readings for a demo meter (contract 8.4).
/// The meter simulator sends the new readings after that.
class DemoHistoryScreen extends StatefulWidget {
  const DemoHistoryScreen({super.key, required this.meterId});
  final int meterId;

  @override
  State<DemoHistoryScreen> createState() => _DemoHistoryScreenState();
}

class _DemoHistoryScreenState extends State<DemoHistoryScreen> {
  int _days = 365;
  String _profile = 'TYPICAL';
  bool _busy = false;
  SimulateResult? _result;

  Future<void> _create() async {
    setState(() => _busy = true);
    try {
      final r = await context.read<ReadingsApi>().simulate(widget.meterId, _days, _profile);
      if (!mounted) return;
      setState(() => _result = r);
      context.read<MetersCubit>().refresh(); // new last reading
    } on ApiError catch (e) {
      if (mounted) showSnack(context, errorText(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final profiles = {
      'LOW': (l.profileLow, l.profileLowSub),
      'TYPICAL': (l.profileTypical, l.profileTypicalSub),
      'HIGH': (l.profileHigh, l.profileHighSub),
    };

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: BackHeader(title: l.demoHistory, subtitle: l.demoHistorySub),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                children: [
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text(l.days, style: const TextStyle(color: AppColors.textMuted, fontSize: 16))),
                            Text('$_days', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                          ],
                        ),
                        Slider(
                          value: _days.toDouble(),
                          min: 1,
                          max: 365,
                          divisions: 364,
                          activeColor: AppColors.amber,
                          onChanged: (v) => setState(() => _days = v.round()),
                        ),
                        Wrap(
                          spacing: 8,
                          children: [
                            for (final d in const [30, 90, 180, 365])
                              ActionChip(
                                label: Text('$d'),
                                backgroundColor: d == _days ? AppColors.slateFill : AppColors.cardRaised,
                                side: const BorderSide(color: AppColors.border),
                                onPressed: () => setState(() => _days = d),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  for (final e in profiles.entries) ...[
                    _ProfileTile(
                      title: e.value.$1,
                      subtitle: e.value.$2,
                      selected: _profile == e.key,
                      onTap: () => setState(() => _profile = e.key),
                    ),
                    const SizedBox(height: 10),
                  ],
                  const SizedBox(height: 4),
                  Text(l.demoTip, style: const TextStyle(color: AppColors.textMuted, fontSize: 14)),
                  if (_result != null) ...[
                    const SizedBox(height: 16),
                    AppCard(
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle_outline_rounded, color: AppColors.green),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              l.demoResult(
                                _result!.generatedCount,
                                fmtDayMonth(_result!.from, lang),
                                fmtDayMonth(_result!.to, lang),
                                fmtKwh(_result!.averageDailyKwh),
                              ),
                              style: const TextStyle(fontSize: 15, height: 1.4),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: PrimaryButton(label: l.createReadings, loading: _busy, onPressed: _create),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({required this.title, required this.subtitle, required this.selected, required this.onTap});
  final String title, subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: selected ? AppColors.amber : AppColors.border, width: selected ? 1.5 : 1),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                      Text(subtitle, style: const TextStyle(color: AppColors.textMuted, fontSize: 14)),
                    ],
                  ),
                ),
                Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off,
                    color: selected ? AppColors.amber : AppColors.textMuted),
              ],
            ),
          ),
        ),
      );
}
