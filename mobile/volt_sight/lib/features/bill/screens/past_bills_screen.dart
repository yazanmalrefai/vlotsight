import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/format.dart';
import '../../../core/l10n.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/common.dart';
import '../../meters/meters_cubit.dart';
import '../bill_api.dart';
import '../bill_models.dart';

/// 06.2 Past bills: one year at a time, newest first. Forecasts are not in this list.
class PastBillsScreen extends StatefulWidget {
  const PastBillsScreen({super.key, required this.meterId});
  final int meterId;

  @override
  State<PastBillsScreen> createState() => _PastBillsScreenState();
}

class _PastBillsScreenState extends State<PastBillsScreen> {
  int _year = DateTime.now().year;
  List<BillListItem>? _items;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _items = null;
      _error = null;
    });
    try {
      final items = await context.read<BillApi>().history(widget.meterId, _year);
      if (mounted) setState(() => _items = items);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final meters = context.read<MetersCubit>().state.meters.where((m) => m.meterId == widget.meterId);
    final meterName = meters.isEmpty ? '' : meters.first.displayName;

    Widget body;
    if (_error != null) {
      body = ErrorView(error: _error!, onRetry: _load);
    } else if (_items == null) {
      body = const Center(child: CircularProgressIndicator());
    } else {
      body = ListView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        children: [
          if (_items!.isEmpty)
            AppCard(
              child: Text(l.noBillsYear,
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 16)),
            )
          else
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Column(
                children: [
                  for (var i = 0; i < _items!.length; i++) ...[
                    if (i > 0) const Divider(height: 1, color: AppColors.border),
                    _BillTile(item: _items![i], lang: lang),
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
                  child: Text(l.oldBillsTariff,
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 15)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Disclaimer(),
        ],
      );
    }

    final thisYear = DateTime.now().year;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: Row(
                children: [
                  Expanded(child: BackHeader(title: l.pastBills, subtitle: meterName)),
                  // Year filter.
                  PopupMenuButton<int>(
                    initialValue: _year,
                    onSelected: (y) {
                      setState(() => _year = y);
                      _load();
                    },
                    itemBuilder: (_) => [
                      for (var y = thisYear; y > thisYear - 5; y--)
                        PopupMenuItem(value: y, child: Text('$y')),
                    ],
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 20),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('$_year',
                              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                          const SizedBox(width: 6),
                          const Icon(Icons.keyboard_arrow_down_rounded),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

class _BillTile extends StatelessWidget {
  const _BillTile({required this.item, required this.lang});
  final BillListItem item;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return InkWell(
      onTap: () => context.push('/bills/${item.billId}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 48,
              alignment: Alignment.center,
              decoration:
                  BoxDecoration(color: AppColors.cardRaised, borderRadius: BorderRadius.circular(14)),
              child: Text(latinDigits(DateFormat('MMM', lang).format(item.periodStart)),
                  style: const TextStyle(
                      color: AppColors.slate, fontWeight: FontWeight.w700, fontSize: 15)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ValueUnit(fmtKwh(item.totalKwh), l.unitKwh, size: 20),
                  Text(item.isComplete ? l.complete : l.notComplete,
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 15)),
                ],
              ),
            ),
            ValueUnit(fmtJd(item.totalJd), l.unitJd, size: 20),
          ],
        ),
      ),
    );
  }
}
