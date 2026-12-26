import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/format.dart';
import '../../../core/l10n.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/common.dart';
import '../../meters/meters_cubit.dart';
import '../appliance_models.dart';
import '../appliances_api.dart';

String applianceName(AppLocalizations l, String type) => switch (type) {
      'AIR_CONDITIONER' => l.appAirConditioner,
      'REFRIGERATOR' => l.appRefrigerator,
      'WASHING_MACHINE' => l.appWashingMachine,
      'WATER_HEATER' => l.appWaterHeater,
      'ELECTRIC_HEATER' => l.appElectricHeater,
      'TELEVISION' => l.appTelevision,
      'OVEN' => l.appOven,
      'MICROWAVE' => l.appMicrowave,
      'IRON' => l.appIron,
      'LIGHTING' => l.appLighting,
      'WATER_PUMP' => l.appWaterPump,
      _ => l.appOther,
    };

IconData applianceIcon(String type) => switch (type) {
      'AIR_CONDITIONER' => Icons.ac_unit_rounded,
      'REFRIGERATOR' => Icons.kitchen_outlined,
      'WASHING_MACHINE' => Icons.local_laundry_service_outlined,
      'WATER_HEATER' => Icons.hot_tub_outlined,
      'ELECTRIC_HEATER' => Icons.local_fire_department_outlined,
      'TELEVISION' => Icons.tv_rounded,
      'OVEN' => Icons.outdoor_grill_outlined,
      'MICROWAVE' => Icons.microwave_outlined,
      'IRON' => Icons.iron_outlined,
      'LIGHTING' => Icons.lightbulb_outline_rounded,
      'WATER_PUMP' => Icons.water_drop_outlined,
      _ => Icons.power_outlined,
    };

/// "High / Normal / Low" next to a reference model. Nothing without a reference.
class ComparisonChip extends StatelessWidget {
  const ComparisonChip(this.status, {super.key});
  final String? status;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final (text, color) = switch (status) {
      'ABOVE_REFERENCE' => (l.cmpHigh, AppColors.coral),
      'BELOW_REFERENCE' => (l.cmpLow, AppColors.green),
      'NEAR_REFERENCE' => (l.cmpNormal, AppColors.slate),
      _ => ('', AppColors.textMuted),
    };
    if (text.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(10)),
      child: Text(text, style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w700)),
    );
  }
}

/// "2,100 W · 6 h a day"
String powerHours(AppLocalizations l, Appliance a) =>
    '${fmtKwhExact(a.ratedPowerW)} ${l.unitW} · ${l.hoursADay(fmtKwhExact(a.hoursPerDay))}';

/// 07.1 Appliances of one meter, with their estimated use.
class AppliancesScreen extends StatefulWidget {
  const AppliancesScreen({super.key, required this.meterId});
  final int meterId;

  @override
  State<AppliancesScreen> createState() => _AppliancesScreenState();
}

class _AppliancesScreenState extends State<AppliancesScreen> {
  List<Appliance>? _items;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final items = await context.read<AppliancesApi>().list(widget.meterId);
      // What uses the most first.
      items.sort((a, b) => b.estimatedMonthlyKwh.compareTo(a.estimatedMonthlyKwh));
      if (mounted) setState(() => _items = items);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _open(String location, {Object? extra}) async {
    final changed = await context.push<bool>(location, extra: extra);
    if (changed == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final meters = context.read<MetersCubit>().state.meters.where((m) => m.meterId == widget.meterId);
    final items = _items;

    Widget body;
    if (items == null && _error == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (items == null) {
      body = ErrorView(error: _error!, onRetry: _load);
    } else {
      final total = items.fold<double>(0, (s, a) => s + a.estimatedMonthlyKwh);
      body = RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          children: [
            if (items.isEmpty)
              AppCard(
                child: Column(
                  children: [
                    const Icon(Icons.power_outlined, size: 40, color: AppColors.textMuted),
                    const SizedBox(height: 12),
                    Text(l.noAppliances,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 16)),
                  ],
                ),
              )
            else ...[
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.appliancesTotal, style: const TextStyle(color: AppColors.textMuted, fontSize: 16)),
                    const SizedBox(height: 4),
                    ValueUnit(fmtKwh(total), l.kwhAMonth, size: 34),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Column(
                  children: [
                    for (var i = 0; i < items.length; i++) ...[
                      if (i > 0) const Divider(height: 1, color: AppColors.border),
                      _ApplianceTile(
                        a: items[i],
                        onTap: () => _open('/appliances/details', extra: items[i]),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            Text(l.appliancesNote, style: const TextStyle(color: AppColors.textMuted, fontSize: 14)),
          ],
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: BackHeader(
                title: l.appliances,
                subtitle: meters.isEmpty ? l.appliancesSub : '${meters.first.displayName} · ${l.appliancesSub}',
              ),
            ),
            Expanded(child: body),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => _open('/meters/${widget.meterId}/appliances/add'),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(l.addAppliance),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ApplianceTile extends StatelessWidget {
  const _ApplianceTile({required this.a, required this.onTap});
  final Appliance a;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            IconTile(applianceIcon(a.applianceType)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(applianceName(l, a.applianceType),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  Text(powerHours(l, a), style: const TextStyle(color: AppColors.textMuted, fontSize: 14)),
                  if (a.comparison != null) ...[const SizedBox(height: 4), ComparisonChip(a.comparison)],
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(fmtKwh(a.estimatedMonthlyKwh),
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                Text(l.kwhAMonth, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 07.2 One appliance. The data comes from the list (there is no call for one appliance).
class ApplianceDetailsScreen extends StatefulWidget {
  const ApplianceDetailsScreen({super.key, required this.appliance});
  final Appliance appliance;

  @override
  State<ApplianceDetailsScreen> createState() => _ApplianceDetailsScreenState();
}

class _ApplianceDetailsScreenState extends State<ApplianceDetailsScreen> {
  late Appliance _a = widget.appliance;
  bool _changed = false, _deleting = false;

  Future<void> _edit() async {
    final saved = await context.push<Appliance>('/appliances/edit', extra: _a);
    if (saved != null) {
      setState(() {
        _a = saved;
        _changed = true;
      });
    }
  }

  Future<void> _delete() async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.deleteApplianceTitle),
        content: Text(l.deleteApplianceBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.coral),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _deleting = true);
    try {
      await context.read<AppliancesApi>().delete(_a.applianceId);
      if (mounted) context.pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _deleting = false);
      showSnack(context, errorText(context, e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final a = _a;
    final ref = a.reference;
    const muted = TextStyle(color: AppColors.textMuted, fontSize: 15);

    return PopScope(
      canPop: false,
      // Tell the list to reload when the appliance was edited.
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.pop(_changed);
      },
      child: Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            children: [
              BackHeader(
                title: applianceName(l, a.applianceType),
                subtitle: powerHours(l, a),
                onBack: () => context.pop(_changed),
              ),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.estimatedUse, style: muted),
                    const SizedBox(height: 4),
                    ValueUnit(fmtKwh(a.estimatedMonthlyKwh), l.kwhAMonth, size: 40),
                    Text('${fmtKwhExact(a.estimatedDailyKwh)} ${l.kwhADay}', style: muted),
                    if (a.shareOfMonthPercent != null) ...[
                      const SizedBox(height: 14),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: (a.shareOfMonthPercent! / 100).clamp(0.0, 1.0),
                          minHeight: 10,
                          backgroundColor: AppColors.border,
                          color: AppColors.amber,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(l.shareOfLastMonth(a.shareOfMonthPercent!.toStringAsFixed(1)), style: muted),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              AppCard(
                child: ref == null
                    ? Text(l.noReferenceChosen, style: muted)
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(child: Text(l.comparedWithReference, style: muted)),
                              ComparisonChip(a.comparison),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _PowerRow(l.yourAppliance, a.ratedPowerW, a.ratedPowerW, ref.ratedPowerW),
                          const SizedBox(height: 10),
                          _PowerRow(ref.label.isEmpty ? l.reference : ref.label, ref.ratedPowerW,
                              a.ratedPowerW, ref.ratedPowerW),
                          if (a.differencePercent != null) ...[
                            const SizedBox(height: 10),
                            Text(
                              a.differencePercent! >= 0
                                  ? l.morePowerThanRef(a.differencePercent!.toStringAsFixed(1))
                                  : l.lessPowerThanRef(a.differencePercent!.abs().toStringAsFixed(1)),
                              style: muted,
                            ),
                          ],
                        ],
                      ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _deleting ? null : _edit,
                icon: const Icon(Icons.edit_outlined),
                label: Text(l.edit),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: AppColors.coral),
                onPressed: _deleting ? null : _delete,
                icon: const Icon(Icons.delete_outline_rounded),
                label: Text(l.deleteAppliance),
              ),
              const SizedBox(height: 14),
              Text(l.appliancesNote, style: const TextStyle(color: AppColors.textMuted, fontSize: 14)),
            ],
          ),
        ),
      ),
    );
  }
}

/// A label, a bar as long as the power, and the power in W.
class _PowerRow extends StatelessWidget {
  const _PowerRow(this.label, this.power, this.a, this.b);
  final String label;
  final double power, a, b;

  @override
  Widget build(BuildContext context) {
    final max = a > b ? a : b;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: const TextStyle(fontSize: 15))),
            Text('${fmtKwhExact(power)} ${context.l10n.unitW}',
                textDirection: TextDirection.ltr, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: max <= 0 ? 0 : power / max,
            minHeight: 8,
            backgroundColor: AppColors.border,
            color: AppColors.slate,
          ),
        ),
      ],
    );
  }
}
