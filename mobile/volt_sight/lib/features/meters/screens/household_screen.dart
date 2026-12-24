import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_error.dart';
import '../../../core/l10n.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/common.dart';
import '../meter_models.dart';
import '../meters_api.dart';
import '../meters_cubit.dart';

/// 03.7 Household profile. Every field is optional; all fields are always sent.
class HouseholdScreen extends StatefulWidget {
  const HouseholdScreen({super.key, required this.meterId});
  final int meterId;

  @override
  State<HouseholdScreen> createState() => _HouseholdScreenState();
}

class _HouseholdScreenState extends State<HouseholdScreen> {
  final _form = GlobalKey<FormState>();
  final _people = TextEditingController();
  final _area = TextEditingController();
  bool? _hasAc;
  String? _waterHeater, _heating;

  bool _loading = true;
  bool _saving = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _people.dispose();
    _area.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final p = await context.read<MetersApi>().householdProfile(widget.meterId);
      if (!mounted) return;
      if (p != null) {
        _people.text = p.occupants?.toString() ?? '';
        _area.text = p.areaM2 == null ? '' : _trimZeros(p.areaM2!);
        _hasAc = p.hasAc;
        _waterHeater = p.waterHeaterType;
        _heating = p.heatingType;
      }
      setState(() => _loading = false);
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = e;
        });
      }
    }
  }

  String _trimZeros(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final profile = HouseholdProfile(
      occupants: int.tryParse(_people.text.trim()),
      areaM2: double.tryParse(_area.text.trim()),
      hasAc: _hasAc,
      waterHeaterType: _waterHeater,
      heatingType: _heating,
    );
    try {
      await context.read<MetersApi>().saveHouseholdProfile(widget.meterId, profile);
      if (!mounted) return;
      context.read<MetersCubit>().refresh(); // updates hasHouseholdProfile
      showSnack(context, context.l10n.saved);
      context.pop();
    } on ApiError catch (e) {
      if (mounted) showSnack(context, errorText(context, e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final meter = context.read<MetersCubit>().state.meters.where((m) => m.meterId == widget.meterId);
    final name = meter.isEmpty ? '' : meter.first.displayName;

    Widget body;
    if (_loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (_error != null) {
      body = ErrorView(error: _error!, onRetry: _load);
    } else {
      body = Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _people,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(labelText: l.people),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return null;
                      final n = int.tryParse(v.trim());
                      return n == null || n < 1 ? l.vWholeNumber : null;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _area,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(labelText: l.area),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return null;
                      final n = double.tryParse(v.trim());
                      return n == null || n < 0.01 ? l.vPositiveNumber : null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ToggleCard(
              icon: Icons.ac_unit_rounded,
              title: l.airConditioning,
              subtitle: l.airConditioningSub,
              value: _hasAc ?? false,
              onChanged: (v) => setState(() => _hasAc = v),
            ),
            const SizedBox(height: 20),
            Text(l.waterHeater, style: const TextStyle(color: AppColors.textMuted, fontSize: 16)),
            const SizedBox(height: 10),
            ChoiceChips<String>(
              options: {
                'ELECTRIC': l.typeElectric,
                'SOLAR': l.typeSolar,
                'GAS': l.typeGas,
                'NONE': l.typeNone,
              },
              selected: _waterHeater,
              onChanged: (v) => setState(() => _waterHeater = v),
            ),
            const SizedBox(height: 20),
            Text(l.heating, style: const TextStyle(color: AppColors.textMuted, fontSize: 16)),
            const SizedBox(height: 10),
            ChoiceChips<String>(
              options: {
                'ELECTRIC': l.typeElectric,
                'GAS': l.typeGas,
                'DIESEL': l.typeDiesel,
                'NONE': l.typeNone,
              },
              selected: _heating,
              onChanged: (v) => setState(() => _heating = v),
            ),
            const SizedBox(height: 20),
            AppCard(
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded, color: AppColors.textMuted),
                  const SizedBox(width: 12),
                  Expanded(
                      child: Text(l.householdNote,
                          style: const TextStyle(color: AppColors.textMuted, fontSize: 15))),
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
              child: BackHeader(title: l.householdProfile, subtitle: l.householdSubtitle(name)),
            ),
            Expanded(child: body),
            if (!_loading && _error == null)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                child: PrimaryButton(label: l.saveProfile, loading: _saving, onPressed: _save),
              ),
          ],
        ),
      ),
    );
  }
}
