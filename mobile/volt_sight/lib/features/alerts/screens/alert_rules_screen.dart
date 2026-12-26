import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/common.dart';
import '../../meters/meters_cubit.dart';
import '../alert_models.dart';
import '../alert_widgets.dart';
import '../alerts_api.dart';

/// 08.3 Alert rules of one meter: a switch to pause each, tap to edit, Add rule.
class AlertRulesScreen extends StatefulWidget {
  const AlertRulesScreen({super.key, required this.meterId});
  final int meterId;

  @override
  State<AlertRulesScreen> createState() => _AlertRulesScreenState();
}

class _AlertRulesScreenState extends State<AlertRulesScreen> {
  List<AlertRule>? _rules;
  Object? _error;
  final _saving = <int>{}; // rules whose switch is being saved

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final rules = await context.read<AlertsApi>().rules(widget.meterId);
      rules.sort((a, b) => ruleTypes.indexOf(a.ruleType).compareTo(ruleTypes.indexOf(b.ruleType)));
      if (mounted) setState(() => _rules = rules);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _toggle(AlertRule rule, bool active) async {
    setState(() => _saving.add(rule.ruleId));
    try {
      final saved = await context.read<AlertsApi>().updateRule(rule, isActive: active);
      if (!mounted) return;
      setState(() => _rules = [for (final r in _rules!) r.ruleId == saved.ruleId ? saved : r]);
    } catch (e) {
      if (mounted) showSnack(context, errorText(context, e));
    } finally {
      if (mounted) setState(() => _saving.remove(rule.ruleId));
    }
  }

  /// Opens add or edit; reloads when something changed.
  Future<void> _open(String location, {Object? extra}) async {
    final changed = await context.push<bool>(location, extra: extra);
    if (changed == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final meters = context.read<MetersCubit>().state.meters.where((m) => m.meterId == widget.meterId);
    final name = meters.isEmpty ? '' : '${meters.first.displayName} · ';
    final rules = _rules;
    final missing = rules == null ? const <String>[] : ruleTypes.where((t) => rules.every((r) => r.ruleType != t)).toList();

    Widget body;
    if (rules == null && _error == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (rules == null) {
      body = ErrorView(error: _error!, onRetry: _load);
    } else {
      body = RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          children: [
            if (rules.isEmpty)
              AppCard(child: Text(l.noRules, style: const TextStyle(color: AppColors.textMuted, fontSize: 16)))
            else
              AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Column(
                  children: [
                    for (var i = 0; i < rules.length; i++) ...[
                      if (i > 0) const Divider(height: 1, color: AppColors.border),
                      InkWell(
                        onTap: () => _open('/alert-rules/edit', extra: rules[i]),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Row(
                            children: [
                              AlertIconTile(rules[i].ruleType),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(ruleName(l, rules[i].ruleType),
                                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                                    Text(ruleSummary(l, rules[i]),
                                        style: const TextStyle(color: AppColors.textMuted, fontSize: 14)),
                                  ],
                                ),
                              ),
                              Switch(
                                value: rules[i].isActive,
                                onChanged: _saving.contains(rules[i].ruleId) ? null : (v) => _toggle(rules[i], v),
                                activeThumbColor: Colors.black,
                                activeTrackColor: AppColors.amber,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            const SizedBox(height: 14),
            AppCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline_rounded, color: AppColors.textMuted),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(l.rulesOncePerMonth,
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 15)),
                  ),
                ],
              ),
            ),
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
              child: BackHeader(title: l.alertRules, subtitle: '$name${l.checkedAfterReading}'),
            ),
            Expanded(child: body),
            // One rule of each type: hide Add rule when all four exist.
            if (missing.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () =>
                        _open('/meters/${widget.meterId}/alert-rules/add', extra: missing),
                    icon: const Icon(Icons.add_rounded),
                    label: Text(l.addRule),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
