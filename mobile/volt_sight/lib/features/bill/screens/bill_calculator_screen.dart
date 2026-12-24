import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/format.dart';
import '../../../core/l10n.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/common.dart';
import '../bill_api.dart';
import '../bill_models.dart';
import '../bill_widgets.dart';
import '../tier_bar.dart';

/// 06.4 Bill calculator: "What will I pay if I use this much?" Nothing is saved.
class BillCalculatorScreen extends StatefulWidget {
  const BillCalculatorScreen({super.key, this.categoryCode});
  final String? categoryCode;

  @override
  State<BillCalculatorScreen> createState() => _BillCalculatorScreenState();
}

class _BillCalculatorScreenState extends State<BillCalculatorScreen> {
  static const _maxKwh = 1000000;

  late String _category = widget.categoryCode ?? 'SUBSIDIZED';
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  final _kwh = TextEditingController(text: '300');
  Timer? _debounce;
  BillEstimate? _bill;
  Object? _error;
  bool _loading = false;
  int _request = 0; // only the answer to the last request is shown

  @override
  void initState() {
    super.initState();
    _calculate();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _kwh.dispose();
    super.dispose();
  }

  double? get _kwhValue {
    final v = double.tryParse(_kwh.text.replaceAll(',', '').trim());
    return v == null || v < 0 || v > _maxKwh ? null : v;
  }

  /// Waits a moment while the user types, then calculates again.
  void _changed() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _calculate);
    setState(() {});
  }

  Future<void> _calculate() async {
    final kwh = _kwhValue;
    if (kwh == null) return;
    final request = ++_request;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final bill = await context.read<BillApi>().calculate(_category, kwh, _month);
      if (!mounted || request != _request) return;
      setState(() {
        _bill = bill;
        _loading = false;
      });
    } catch (e) {
      if (!mounted || request != _request) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  Future<void> _pickMonth() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _month,
      firstDate: DateTime(2022, 4),
      lastDate: DateTime(DateTime.now().year + 1, 12, 31),
      initialDatePickerMode: DatePickerMode.year,
    );
    if (picked == null) return;
    setState(() => _month = DateTime(picked.year, picked.month));
    _calculate();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final bill = _bill;
    final invalid = _kwhValue == null;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          children: [
            BackHeader(title: l.billCalculator, subtitle: l.calculatorSub),
            SegmentedPicker<String>(
              options: {
                'SUBSIDIZED': l.catSubsidizedShort,
                'NON_SUBSIDIZED': l.catNonSubsidizedShort,
                'SERVICE_METER': l.catServiceShort,
              },
              selected: _category,
              onChanged: (c) {
                setState(() => _category = c);
                _calculate();
              },
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: _kwh,
                    onChanged: (_) => _changed(),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                    textDirection: TextDirection.ltr,
                    decoration: InputDecoration(
                      labelText: l.kwhInMonth,
                      errorText: invalid ? l.kwhRange : null,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: _pickMonth,
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: l.month,
                        suffixIcon: const Icon(Icons.calendar_today_outlined),
                      ),
                      child: Text(latinDigits(fmtMonthYear(_month, lang)),
                          style: const TextStyle(fontSize: 16)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (_error != null && !invalid)
              AppCard(
                child: Text(errorText(context, _error!),
                    style: const TextStyle(color: AppColors.coral, fontSize: 16)),
              )
            else if (bill == null)
              const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()))
            else
              Opacity(
                // Fade the old result while the new one is coming.
                opacity: _loading || invalid ? 0.5 : 1,
                child: Column(
                  children: [
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.estimatedBill,
                              style: const TextStyle(color: AppColors.textMuted, fontSize: 16)),
                          const SizedBox(height: 4),
                          ValueUnit(fmtJd(bill.totalJd), l.unitJd, size: 46),
                          const SizedBox(height: 14),
                          TierBar(bill: bill),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    BillBreakdown(bill: bill),
                    if (bill.ceilingApplied) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: AppColors.green.withValues(alpha: 0.5)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.verified_user_outlined, color: AppColors.green),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(l.ceilingAppliedNote,
                                  style: const TextStyle(color: AppColors.green, fontSize: 16)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            const SizedBox(height: 20),
            const Disclaimer(),
          ],
        ),
      ),
    );
  }
}
