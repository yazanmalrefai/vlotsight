import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../core/widgets/common.dart';
import 'bill_models.dart';

/// "Subsidized" pill at the top of the bill screens.
class CategoryBadge extends StatelessWidget {
  const CategoryBadge(this.code, {super.key});
  final String code;

  @override
  Widget build(BuildContext context) {
    final color = code == 'SUBSIDIZED' ? AppColors.green : AppColors.slate;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(categoryName(context.l10n, code),
          style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 15)),
    );
  }
}

/// Title + subtitle on the start side and the category pill on the end side.
class BillTitle extends StatelessWidget {
  const BillTitle({super.key, required this.title, required this.subtitle, this.categoryCode});
  final String title, subtitle;
  final String? categoryCode;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w800)),
                Text(subtitle, style: const TextStyle(color: AppColors.textMuted, fontSize: 16)),
              ],
            ),
          ),
          if (categoryCode != null) CategoryBadge(categoryCode!),
        ],
      );
}

/// The steps of a bill (FR-15): one line per tier, energy, deduction, ceiling,
/// other charges and the total.
class BillBreakdown extends StatelessWidget {
  const BillBreakdown({super.key, required this.bill});
  final BillEstimate bill;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cut = bill.ceilingCutJd;
    return AppCard(
      child: Column(
        children: [
          for (final line in bill.lines)
            _Row(
              l.tierLine(line.tierNo, fmtKwhExact(line.kwh), line.rateFils.round()),
              fmtJd(line.amountJd),
            ),
          if (bill.lines.length > 1) _Row(l.energy, fmtJd(bill.energyJd), bold: true),
          if (bill.deductionJd > 0 || bill.categoryCode == 'SUBSIDIZED')
            _Row(l.subsidyDeduction, _minus(bill.deductionJd), color: AppColors.green),
          if (cut > 0) _Row(l.ceiling, _minus(cut), color: AppColors.green),
          _Row(l.otherCharges, fmtJd(bill.otherChargesJd)),
          const Divider(height: 28, color: AppColors.border),
          _Row(l.total, '${fmtJd(bill.totalJd)} ${l.unitJd}', bold: true),
        ],
      ),
    );
  }

  static String _minus(double v) => v > 0 ? '−${fmtJd(v)}' : fmtJd(v);
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.bold = false, this.color});
  final String label, value;
  final bool bold;
  final Color? color;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          children: [
            Expanded(
              child: Text(label,
                  style: TextStyle(
                    fontSize: 16,
                    color: bold ? AppColors.text : AppColors.textMuted,
                    fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
                  )),
            ),
            const SizedBox(width: 12),
            // Long values (e.g. "Not reached" in Arabic) may wrap; numbers stay left-to-right.
            Flexible(
              child: Text(value,
                  textAlign: TextAlign.end,
                  textDirection: _hasLetters(value) ? null : TextDirection.ltr,
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: color)),
            ),
          ],
        ),
      );
}

/// A label on the start side and a value on the end side (the "Without subsidy" card).
class InfoRow extends StatelessWidget {
  const InfoRow(this.label, this.value, {super.key});
  final String label, value;

  @override
  Widget build(BuildContext context) => _Row(label, value);
}

/// True for text like "Not reached"; false for amounts like "−2.000" (only digits, signs and units).
bool _hasLetters(String s) => RegExp(r'[A-Za-z\u0621-\u064A]{3,}').hasMatch(s.replaceAll('د.أ', ''));
