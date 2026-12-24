import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_error.dart';
import '../../../core/format.dart';
import '../../../core/l10n.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/common.dart';
import '../alert_models.dart';
import '../alert_widgets.dart';
import '../alerts_api.dart';

/// 08.4 Add rule (give [meterId] and the [types] the meter does not have yet)
/// or 08.5 Edit rule (give [rule]). Pops with `true` when something changed.
class RuleFormScreen extends StatefulWidget {
  const RuleFormScreen({super.key, this.meterId, this.types = const [], this.rule})
      : assert(rule != null || meterId != null);
  final int? meterId;
  final List<String> types;
  final AlertRule? rule;

  @override
  State<RuleFormScreen> createState() => _RuleFormScreenState();
}

class _RuleFormScreenState extends State<RuleFormScreen> {
  late String _type = widget.rule?.ruleType ?? widget.types.first;
  late bool _active = widget.rule?.isActive ?? true;
  late final _limit = TextEditingController(
      text: widget.rule?.thresholdValue == null ? '' : fmtKwhExact(widget.rule!.thresholdValue!).replaceAll(',', ''));
  String? _limitError;
  bool _saving = false;

  bool get _edit => widget.rule != null;
  bool get _hasLimit => _type != 'ABOVE_FORECAST';

  @override
  void dispose() {
    _limit.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = context.l10n;
    double? limit;
    if (_hasLimit) {
      limit = double.tryParse(_limit.text.trim());
      if (limit == null || limit <= 0 || limit > 99999999.999) {
        setState(() => _limitError = l.limitInvalid);
        return;
      }
    }
    setState(() {
      _saving = true;
      _limitError = null;
    });
    final api = context.read<AlertsApi>();
    try {
      if (_edit) {
        await api.updateRule(widget.rule!, threshold: limit, isActive: _active);
      } else {
        await api.addRule(widget.meterId!, _type, limit);
      }
      if (mounted) context.pop(true);
    } on ApiError catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      if (e.code == 'INVALID_THRESHOLD') {
        setState(() => _limitError = l.limitInvalid);
      } else {
        showSnack(context, e.code == 'RULE_EXISTS' ? l.errRuleExists : errorText(context, e));
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showSnack(context, errorText(context, e));
    }
  }

  Future<void> _delete() async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.deleteRuleTitle),
        content: Text(l.deleteRuleBody),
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
    setState(() => _saving = true);
    try {
      await context.read<AlertsApi>().deleteRule(widget.rule!.ruleId);
      if (mounted) context.pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showSnack(context, errorText(context, e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final unit = ruleUnit(l, _type);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          children: [
            BackHeader(
              title: _edit ? ruleName(l, _type) : l.addRule,
              subtitle: _edit ? l.editRuleSub : l.addRuleSub,
            ),
            // Add: choose the type. Edit: the type cannot change.
            if (!_edit) ...[
              for (final t in widget.types) ...[
                _TypeTile(
                  type: t,
                  selected: t == _type,
                  onTap: () => setState(() {
                    _type = t;
                    _limitError = null;
                  }),
                ),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 6),
            ],
            if (_hasLimit) ...[
              TextField(
                controller: _limit,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(
                  labelText: l.limit,
                  suffixText: unit,
                  helperText: _type == 'TIER_WARNING' ? l.tierLimitHelp : null,
                  errorText: _limitError,
                ),
              ),
              const SizedBox(height: 14),
            ] else ...[
              AppCard(
                child: Text(l.aboveForecastHelp,
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 15)),
              ),
              const SizedBox(height: 14),
            ],
            if (_edit)
              ToggleCard(
                icon: Icons.notifications_active_outlined,
                title: l.ruleActive,
                subtitle: _active ? l.ruleActiveOn : l.ruleActiveOff,
                value: _active,
                onChanged: (v) => setState(() => _active = v),
              ),
            const SizedBox(height: 24),
            PrimaryButton(label: _edit ? l.save : l.addRule, loading: _saving, onPressed: _save),
            if (_edit) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: AppColors.coral),
                onPressed: _saving ? null : _delete,
                icon: const Icon(Icons.delete_outline_rounded),
                label: Text(l.deleteRule),
              ),
              const SizedBox(height: 8),
              Text(l.deleteRuleNote,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 14)),
            ],
          ],
        ),
      ),
    );
  }
}

class _TypeTile extends StatelessWidget {
  const _TypeTile({required this.type, required this.selected, required this.onTap});
  final String type;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final desc = switch (type) {
      'BUDGET_JD' => l.ruleBudgetDesc,
      'TIER_WARNING' => l.ruleTierDesc,
      'ABOVE_FORECAST' => l.ruleAboveForecastDesc,
      _ => l.ruleKwhLimitDesc,
    };
    return Material(
      color: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: selected ? AppColors.amber : AppColors.border, width: selected ? 1.5 : 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              AlertIconTile(type, highlight: selected),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(ruleName(l, type), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    Text(desc, style: const TextStyle(color: AppColors.textMuted, fontSize: 14)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
