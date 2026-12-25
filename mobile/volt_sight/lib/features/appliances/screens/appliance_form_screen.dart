import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_error.dart';
import '../../../core/format.dart';
import '../../../core/l10n.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/common.dart';
import '../appliance_models.dart';
import '../appliances_api.dart';
import 'appliances_screen.dart';

/// 07.3 Add an appliance (give [meterId]) or edit one (give [appliance]).
/// Add pops with `true`; edit pops with the saved [Appliance].
class ApplianceFormScreen extends StatefulWidget {
  const ApplianceFormScreen({super.key, this.meterId, this.appliance})
      : assert(meterId != null || appliance != null);
  final int? meterId;
  final Appliance? appliance;

  @override
  State<ApplianceFormScreen> createState() => _ApplianceFormScreenState();
}

class _ApplianceFormScreenState extends State<ApplianceFormScreen> {
  late String _type = widget.appliance?.applianceType ?? applianceTypes.first;
  late ApplianceReference? _ref = widget.appliance?.reference;
  late final _power = TextEditingController(
      text: widget.appliance == null ? '' : _plain(widget.appliance!.ratedPowerW));
  late final _hours = TextEditingController(
      text: widget.appliance == null ? '' : _plain(widget.appliance!.hoursPerDay));
  String? _powerError, _hoursError;
  bool _saving = false;

  bool get _edit => widget.appliance != null;

  static String _plain(double v) => fmtKwhExact(v).replaceAll(',', '');

  @override
  void dispose() {
    _power.dispose();
    _hours.dispose();
    super.dispose();
  }

  double? get _powerValue => double.tryParse(_power.text.trim());
  double? get _hoursValue => double.tryParse(_hours.text.trim());

  /// Power for the estimate: the typed one, or the reference's when empty.
  double? get _effectivePower => _power.text.trim().isEmpty ? _ref?.ratedPowerW : _powerValue;

  /// 07.4 Pick a reference model of the chosen type, or "No reference".
  Future<void> _pickReference() async {
    final l = context.l10n;
    final api = context.read<AppliancesApi>();
    final picked = await showModalBottomSheet<(ApplianceReference?,)>(
      context: context,
      backgroundColor: AppColors.card,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (c) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(c).size.height * 0.7),
          child: FutureBuilder<List<ApplianceReference>>(
            future: api.references(_type),
            builder: (c, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()));
              }
              final refs = snap.data ?? const <ApplianceReference>[];
              return ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.all(16),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(l.pickReference,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  ),
                  ListTile(
                    leading: const Icon(Icons.block_rounded, color: AppColors.textMuted),
                    title: Text(l.noReference),
                    selected: _ref == null,
                    onTap: () => Navigator.pop(c, (null,)),
                  ),
                  if (snap.hasError)
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(errorText(context, snap.error!), style: const TextStyle(color: AppColors.coral)),
                    )
                  else if (refs.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(l.noReferencesForType, style: const TextStyle(color: AppColors.textMuted)),
                    ),
                  for (final r in refs)
                    ListTile(
                      leading: Icon(applianceIcon(_type), color: AppColors.slate),
                      title: Text(r.label.isEmpty ? l.reference : r.label),
                      trailing: Text('${fmtKwhExact(r.ratedPowerW)} ${l.unitW}',
                          textDirection: TextDirection.ltr, style: const TextStyle(color: AppColors.textMuted)),
                      selected: _ref?.refId == r.refId,
                      onTap: () => Navigator.pop(c, (r,)),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
    if (picked != null) setState(() => _ref = picked.$1);
  }

  Future<void> _save() async {
    final l = context.l10n;
    final power = _power.text.trim().isEmpty ? null : _powerValue;
    final hours = _hoursValue;
    setState(() {
      // Power: above 0, or empty when a reference gives it.
      _powerError = (_power.text.trim().isEmpty && _ref == null) ||
              (_power.text.trim().isNotEmpty && (power == null || power <= 0 || power > 100000))
          ? l.powerInvalid
          : null;
      _hoursError = hours == null || hours < 0 || hours > 24 ? l.hoursInvalid : null;
    });
    if (_powerError != null || _hoursError != null) return;

    setState(() => _saving = true);
    final api = context.read<AppliancesApi>();
    try {
      if (_edit) {
        final saved = await api.update(widget.appliance!.applianceId, _type, _ref?.refId, power, hours!);
        if (mounted) context.pop(saved);
      } else {
        await api.add(widget.meterId!, _type, _ref?.refId, power, hours!);
        if (mounted) context.pop(true);
      }
    } on ApiError catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        final f = {for (final x in e.fieldErrors.entries) x.key.toLowerCase(): x.value.first};
        _powerError = f['ratedpowerw'] == null ? null : l.powerInvalid;
        _hoursError = f['hoursperday'] == null ? null : l.hoursInvalid;
      });
      if (_powerError == null && _hoursError == null) showSnack(context, errorText(context, e));
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showSnack(context, errorText(context, e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final power = _effectivePower;
    final hours = _hoursValue;
    final daily = power != null && hours != null && hours >= 0 && hours <= 24 ? power * hours / 1000 : null;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          children: [
            BackHeader(title: _edit ? l.editAppliance : l.addAppliance, subtitle: l.applianceFormSub),
            DropdownButtonFormField<String>(
              initialValue: _type,
              decoration: InputDecoration(labelText: l.applianceType),
              items: [
                for (final t in applianceTypes)
                  DropdownMenuItem(
                    value: t,
                    child: Row(
                      children: [
                        Icon(applianceIcon(t), size: 20, color: AppColors.slate),
                        const SizedBox(width: 10),
                        Text(applianceName(l, t)),
                      ],
                    ),
                  ),
              ],
              onChanged: (t) {
                if (t == null || t == _type) return;
                // A reference belongs to one type, so it is cleared.
                setState(() {
                  _type = t;
                  _ref = null;
                });
              },
            ),
            const SizedBox(height: 14),
            ListCard(
              icon: Icons.fact_check_outlined,
              title: l.referenceModel,
              subtitle: _ref == null
                  ? l.referenceOptional
                  : '${_ref!.label.isEmpty ? l.reference : _ref!.label} · ${fmtKwhExact(_ref!.ratedPowerW)} ${l.unitW}',
              onTap: _pickReference,
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _power,
              onChanged: (_) => setState(() {}),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(
                labelText: l.ratedPower,
                suffixText: l.unitW,
                helperText: _ref == null ? l.powerHelp : l.powerFromReference,
                errorText: _powerError,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _hours,
              onChanged: (_) => setState(() {}),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(
                labelText: l.hoursPerDay,
                suffixText: l.unitHours,
                errorText: _hoursError,
              ),
            ),
            const SizedBox(height: 14),
            // The estimate while typing (07.3).
            AppCard(
              child: daily == null
                  ? Text(l.estimateAppearsHere, style: const TextStyle(color: AppColors.textMuted, fontSize: 15))
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.estimatedUse, style: const TextStyle(color: AppColors.textMuted, fontSize: 15)),
                        const SizedBox(height: 4),
                        ValueUnit(fmtKwh(daily * 30), l.kwhAMonth, size: 28),
                        Text('${fmtKwhExact(daily)} ${l.kwhADay}',
                            style: const TextStyle(color: AppColors.textMuted, fontSize: 14)),
                      ],
                    ),
            ),
            const SizedBox(height: 24),
            PrimaryButton(label: l.saveAppliance, loading: _saving, onPressed: _save),
          ],
        ),
      ),
    );
  }
}
