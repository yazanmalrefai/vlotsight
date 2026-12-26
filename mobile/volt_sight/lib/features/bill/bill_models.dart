import '../../core/json.dart';

class BillLine {
  final int tierNo;
  final double fromKwh;
  final double? toKwh; // null for the last (unlimited) tier
  final double kwh, rateFils, amountJd;

  BillLine(this.tierNo, this.fromKwh, this.toKwh, this.kwh, this.rateFils, this.amountJd);

  factory BillLine.fromJson(Map<String, dynamic> j) => BillLine(asInt(j['tierNo']),
      asDouble(j['fromKwh']), asDoubleOrNull(j['toKwh']), asDouble(j['kwh']),
      asDouble(j['rateFils']), asDouble(j['amountJd']));
}

class NextTier {
  final int currentTierNo, nextTierNo;
  final double startsAfterKwh, remainingKwh, nextRateFils;

  NextTier(this.currentTierNo, this.nextTierNo, this.startsAfterKwh, this.remainingKwh,
      this.nextRateFils);

  factory NextTier.fromJson(Map<String, dynamic> j) => NextTier(
      asInt(j['currentTierNo']),
      asInt(j['nextTierNo']),
      asDouble(j['startsAfterKwh']),
      asDouble(j['remainingKwh']),
      asDouble(j['nextRateFils']));
}

class OtherCharge {
  final String name, chargeType;
  final double value, amountJd;

  OtherCharge(this.name, this.chargeType, this.value, this.amountJd);

  factory OtherCharge.fromJson(Map<String, dynamic> j) => OtherCharge(j['name'] as String,
      j['chargeType'] as String, asDouble(j['value']), asDouble(j['amountJd']));
}

class BillEstimate {
  final int? billId, meterId;
  final DateTime periodStart, periodEnd;
  final String categoryCode, tariffName, disclaimer;
  final double totalKwh, energyJd, deductionJd, otherChargesJd, totalJd;
  final bool ceilingApplied, isProjection;
  final double? ceilingNonSubsidizedJd;
  final List<BillLine> lines;
  final List<OtherCharge> otherCharges;
  final NextTier? nextTier;

  BillEstimate({
    this.billId,
    this.meterId,
    required this.periodStart,
    required this.periodEnd,
    required this.categoryCode,
    required this.tariffName,
    required this.disclaimer,
    required this.totalKwh,
    required this.energyJd,
    required this.deductionJd,
    required this.otherChargesJd,
    required this.totalJd,
    required this.ceilingApplied,
    required this.isProjection,
    this.ceilingNonSubsidizedJd,
    required this.lines,
    required this.otherCharges,
    this.nextTier,
  });

  factory BillEstimate.fromJson(Map<String, dynamic> j) => BillEstimate(
        billId: asIntOrNull(j['billId']),
        meterId: asIntOrNull(j['meterId']),
        periodStart: asTime(j['periodStart']),
        periodEnd: asTime(j['periodEnd']),
        categoryCode: j['categoryCode'] as String,
        tariffName: (j['tariff'] as Map<String, dynamic>?)?['name'] as String? ?? '',
        disclaimer: j['disclaimer'] as String,
        totalKwh: asDouble(j['totalKwh']),
        energyJd: asDouble(j['energyJd']),
        deductionJd: asDouble(j['deductionJd']),
        otherChargesJd: asDouble(j['otherChargesJd']),
        totalJd: asDouble(j['totalJd']),
        ceilingApplied: j['ceiling']['applied'] as bool,
        ceilingNonSubsidizedJd: asDoubleOrNull(j['ceiling']['nonSubsidizedJd']),
        isProjection: j['isProjection'] as bool,
        lines: asList(j['lines'], BillLine.fromJson),
        otherCharges: asList(j['otherCharges'] ?? const [], OtherCharge.fromJson),
        nextTier: j['nextTier'] == null ? null : NextTier.fromJson(j['nextTier']),
      );

  /// How much the ceiling took off (0 when not applied). The API sends only `ceiling.applied`,
  /// so it is what is missing between the parts and the total.
  double get ceilingCutJd {
    if (!ceilingApplied) return 0;
    final cut = energyJd - deductionJd + otherChargesJd - totalJd;
    return cut > 0 ? cut : 0;
  }
}

/// One row of GET /bills (history).
class BillListItem {
  final int billId;
  final DateTime periodStart;
  final double totalKwh, totalJd;
  final bool isComplete;

  BillListItem(this.billId, this.periodStart, this.totalKwh, this.totalJd, this.isComplete);

  factory BillListItem.fromJson(Map<String, dynamic> j) => BillListItem(asInt(j['billId']),
      asTime(j['periodStart']), asDouble(j['totalKwh']), asDouble(j['totalJd']),
      j['isComplete'] as bool);
}

class ForecastPoint {
  final double kwh, jd;
  final int tierNo;

  ForecastPoint(this.kwh, this.jd, this.tierNo);

  factory ForecastPoint.fromJson(Map<String, dynamic> j) =>
      ForecastPoint(asDouble(j['kwh']), asDouble(j['jd']), asInt(j['tierNo']));
}

class Forecast {
  final DateTime asOf, periodEnd;
  final double monthToDateKwh;
  final ForecastPoint predicted, low, high;
  final String method, disclaimer;
  final String? modelName, confidenceNote;
  final int? billId;

  Forecast(this.asOf, this.periodEnd, this.monthToDateKwh, this.predicted, this.low, this.high, this.method,
      this.disclaimer, this.modelName, this.confidenceNote, this.billId);

  factory Forecast.fromJson(Map<String, dynamic> j) => Forecast(
        asTime(j['asOf']),
        asTime(j['periodEnd']),
        asDouble(j['monthToDateKwh']),
        ForecastPoint.fromJson(j['predicted']),
        ForecastPoint.fromJson(j['low']),
        ForecastPoint.fromJson(j['high']),
        j['method'] as String,
        j['disclaimer'] as String,
        (j['model'] as Map<String, dynamic>?)?['name'] as String?,
        j['confidenceNote'] as String?,
        asIntOrNull(j['billId']),
      );
}
