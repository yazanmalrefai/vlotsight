import 'package:flutter_test/flutter_test.dart';
import 'package:volt_sight/core/validators.dart';
import 'package:volt_sight/features/analytics/analytics_models.dart';
import 'package:volt_sight/features/bill/bill_models.dart';
import 'package:volt_sight/l10n/app_localizations_en.dart';

void main() {
  final v = Validators(AppLocalizationsEn());

  test('mobile numbers follow the backend rule', () {
    expect(v.mobile('0791234567'), isNull);
    expect(v.mobile('+962781234567'), isNull);
    expect(v.mobile('0761234567'), isNotNull);
    expect(v.mobile('079123456'), isNotNull);
  });

  test('password needs 8-64 chars with a letter and a digit', () {
    expect(v.password('secret123'), isNull);
    expect(v.password('secret'), isNotNull);
    expect(v.password('12345678'), isNotNull);
    expect(v.password('abcdefgh'), isNotNull);
  });

  test('full name is 2-150 characters', () {
    expect(v.fullName('Al'), isNull);
    expect(v.fullName('A'), isNotNull);
  });

  test('ceiling line is what the ceiling took off (contract 9.1, 1000 kWh subsidized)', () {
    Map<String, dynamic> bill({required bool applied, required double total}) => {
          'periodStart': '2026-12-01',
          'periodEnd': '2026-12-31',
          'categoryCode': 'SUBSIDIZED',
          'disclaimer': 'Estimate – not an official bill',
          'totalKwh': 1000,
          'lines': [],
          'energyJd': 125.0,
          'deductionJd': 0.0,
          'otherChargesJd': 0.0,
          'totalJd': total,
          'ceiling': {'applied': applied, 'nonSubsidizedJd': 120.0},
          'isProjection': false,
        };
    expect(BillEstimate.fromJson(bill(applied: true, total: 120)).ceilingCutJd, closeTo(5, 1e-9));
    expect(BillEstimate.fromJson(bill(applied: false, total: 125)).ceilingCutJd, 0);
  });

  test('chart points: labels parse, unknown stays null, highest skips a partial period', () {
    final c = ChartData.fromJson({
      'totalKwh': 30,
      'averageKwh': 10,
      'points': [
        {'periodStart': '2026-12-01', 'kwh': 9.0, 'costJd': null, 'isPartial': false},
        {'periodStart': '2026-12-02', 'kwh': null, 'costJd': null, 'isPartial': false},
        {'periodStart': '2026-12-03', 'kwh': 21.0, 'costJd': null, 'isPartial': true},
      ],
    });
    expect(c.points[1].kwh, isNull);
    expect(c.highest!.periodStart, DateTime(2026, 12, 1));
    final m = ChartPoint.fromJson({'periodStart': '2026-07', 'kwh': 1, 'isPartial': false});
    expect(m.periodStart, DateTime(2026, 7));
  });
}
