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

/// 03.1 Add meter (when [meter] is null) and 03.5 Edit meter (with 03.6 Delete).
class MeterFormScreen extends StatefulWidget {
  const MeterFormScreen({super.key, this.meter, this.demo = false});

  final Meter? meter;

  /// Opened from "Try a demo meter": the demo switch starts on.
  final bool demo;

  @override
  State<MeterFormScreen> createState() => _MeterFormScreenState();
}

class _MeterFormScreenState extends State<MeterFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _number = TextEditingController(text: widget.meter?.meterNumber);
  late final _nickname = TextEditingController(text: widget.meter?.nickname);
  late int? _companyId = widget.meter?.companyId;
  late String? _govCode = widget.meter?.govCode;
  late String _category = widget.meter?.categoryCode ?? 'SUBSIDIZED';
  late bool _demo = widget.demo;

  Lookups? _lookups;
  Object? _loadError;
  bool _saving = false;
  String? _categoryError;

  bool get _isEdit => widget.meter != null;

  @override
  void initState() {
    super.initState();
    _loadLookups();
  }

  @override
  void dispose() {
    _number.dispose();
    _nickname.dispose();
    super.dispose();
  }

  Future<void> _loadLookups() async {
    setState(() => _loadError = null);
    try {
      final l = await context.read<MetersApi>().lookups();
      if (mounted) setState(() => _lookups = l);
    } catch (e) {
      if (mounted) setState(() => _loadError = e);
    }
  }

  Future<void> _save() async {
    setState(() => _categoryError = null);
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final api = context.read<MetersApi>();
    final meters = context.read<MetersCubit>();
    final nickname = _nickname.text.trim().isEmpty ? null : _nickname.text.trim();
    try {
      if (_isEdit) {
        final m = await api.editMeter(
          widget.meter!.meterId,
          meterNumber: _number.text.trim(),
          companyId: _companyId!,
          govCode: _govCode!,
          categoryCode: _category,
          nickname: nickname,
        );
        meters.updated(m);
        if (!mounted) return;
        showSnack(context, context.l10n.saved);
        context.pop();
      } else {
        final created = await api.addMeter(
          meterNumber: _number.text.trim(),
          companyId: _companyId!,
          govCode: _govCode!,
          categoryCode: _category,
          nickname: nickname,
          isSimulated: _demo,
        );
        await meters.added(created.meter);
        if (mounted) context.pushReplacement('/meters/added', extra: created);
      }
    } on ApiError catch (e) {
      if (!mounted) return;
      if (e.code == 'SUBSIDIZED_METER_EXISTS') {
        setState(() => _categoryError = errorText(context, e));
      } else {
        showSnack(context, errorText(context, e));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final l = context.l10n;
    final m = widget.meter!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: AppColors.card,
        title: Text(l.deleteMeterTitle(m.displayName)),
        content: Text(l.deleteMeterBody, style: const TextStyle(color: AppColors.textMuted)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.keepMeter)),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(l.deleteMeter, style: const TextStyle(color: AppColors.coral)),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _saving = true);
    try {
      await context.read<MetersApi>().deleteMeter(m.meterId);
      if (!mounted) return;
      context.read<MetersCubit>().removed(m.meterId);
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
    final lang = Localizations.localeOf(context).languageCode;

    Widget body;
    if (_lookups == null) {
      body = _loadError != null
          ? ErrorView(error: _loadError!, onRetry: _loadLookups)
          : const Center(child: CircularProgressIndicator());
    } else {
      final lk = _lookups!;
      body = Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          children: [
            TextFormField(
              controller: _number,
              textDirection: TextDirection.ltr,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(labelText: l.meterNumber, hintText: 'JE-4471029'),
              validator: (v) {
                final t = v?.trim() ?? '';
                if (t.isEmpty) return l.vRequired;
                return t.length > 50 ? l.vRequired : null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<int>(
              initialValue: _companyId,
              isExpanded: true,
              decoration: InputDecoration(labelText: l.company),
              dropdownColor: AppColors.cardRaised,
              items: [
                for (final c in lk.companies)
                  DropdownMenuItem(
                      value: c.id, child: Text(companyName(l, c.code, c.nameEn), overflow: TextOverflow.ellipsis)),
              ],
              onChanged: (v) => setState(() => _companyId = v),
              validator: (v) => v == null ? l.vRequired : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _govCode,
              isExpanded: true,
              decoration: InputDecoration(labelText: l.governorate),
              dropdownColor: AppColors.cardRaised,
              items: [
                for (final g in lk.governorates)
                  DropdownMenuItem(value: g.code, child: Text(g.name(lang))),
              ],
              onChanged: (v) => setState(() => _govCode = v),
              validator: (v) => v == null ? l.vRequired : null,
            ),
            const SizedBox(height: 20),
            Text(l.category, style: const TextStyle(color: AppColors.textMuted, fontSize: 16)),
            const SizedBox(height: 10),
            SegmentedPicker<String>(
              options: {
                'SUBSIDIZED': l.catSubsidizedShort,
                'NON_SUBSIDIZED': l.catNonSubsidizedShort,
                'SERVICE_METER': l.catServiceShort,
              },
              selected: _category,
              onChanged: (v) => setState(() {
                _category = v;
                _categoryError = null;
              }),
            ),
            if (_categoryError != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 12, top: 8),
                child: Text(_categoryError!, style: const TextStyle(color: AppColors.coral, fontSize: 14)),
              ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nickname,
              maxLength: 100,
              decoration: InputDecoration(labelText: l.nicknameOptional, counterText: ''),
            ),
            const SizedBox(height: 16),
            if (!_isEdit) ...[
              // The demo switch can only be set when the meter is added.
              ToggleCard(
                icon: Icons.science_outlined,
                title: l.demoMeter,
                subtitle: l.demoMeterSub,
                value: _demo,
                onChanged: (v) => setState(() => _demo = v),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(l.meterNumberHint,
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 15)),
              ),
            ] else ...[
              ListCard(
                icon: Icons.sensors_rounded,
                title: l.deviceTitle,
                subtitle: l.deviceSubtitle,
                onTap: () => context.push('/meters/${widget.meter!.meterId}/device'),
              ),
              const SizedBox(height: 12),
              ListCard(
                icon: Icons.list_alt_rounded,
                title: l.readingHistory,
                subtitle: l.readingHistorySub,
                onTap: () => context.push('/meters/${widget.meter!.meterId}/readings'),
              ),
              if (widget.meter!.isSimulated) ...[
                const SizedBox(height: 12),
                ListCard(
                  icon: Icons.history_rounded,
                  title: l.demoHistory,
                  subtitle: l.demoHistorySub,
                  onTap: () => context.push('/meters/${widget.meter!.meterId}/demo'),
                ),
              ],
              const SizedBox(height: 12),
              ListCard(
                icon: Icons.home_work_outlined,
                title: l.householdProfile,
                subtitle: l.householdProfileSub,
                onTap: () => context.push('/meters/${widget.meter!.meterId}/household'),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: _saving ? null : _delete,
                icon: const Icon(Icons.delete_outline_rounded, color: AppColors.coral),
                label: Text(l.deleteMeter,
                    style: const TextStyle(color: AppColors.coral, fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            ],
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
              child: BackHeader(title: _isEdit ? l.editMeter : l.addMeterTitle),
            ),
            Expanded(child: body),
            if (_lookups != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                child: PrimaryButton(
                  label: _isEdit ? l.save : l.addMeter,
                  loading: _saving,
                  onPressed: _save,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
