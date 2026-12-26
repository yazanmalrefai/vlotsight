import '../../core/json.dart';

/// The appliance types of contract 6.4, in the order the app shows them.
const applianceTypes = [
  'AIR_CONDITIONER',
  'REFRIGERATOR',
  'WATER_HEATER',
  'ELECTRIC_HEATER',
  'WASHING_MACHINE',
  'TELEVISION',
  'OVEN',
  'MICROWAVE',
  'IRON',
  'LIGHTING',
  'WATER_PUMP',
  'OTHER',
];

/// A typical model to compare with (contract 6.4). Brand and model can be null.
class ApplianceReference {
  final int refId;
  final String? brand, model;
  final double ratedPowerW;

  ApplianceReference(this.refId, this.brand, this.model, this.ratedPowerW);

  factory ApplianceReference.fromJson(Map<String, dynamic> j) => ApplianceReference(
      asInt(j['refId']), j['brand'] as String?, j['model'] as String?, asDouble(j['ratedPowerW']));

  /// "Gree GWH18", or just the model when there is no brand.
  String get label => [brand, model].whereType<String>().where((s) => s.trim().isNotEmpty).join(' ');
}

/// One appliance of a home (contract 14.1). All numbers are estimates.
class Appliance {
  final int applianceId, meterId;
  final String applianceType;
  final double ratedPowerW, hoursPerDay, estimatedDailyKwh, estimatedMonthlyKwh;
  final double? shareOfMonthPercent; // null when last month is not complete
  final ApplianceReference? reference;
  final double? differencePercent;
  final String? comparison; // BELOW_REFERENCE, NEAR_REFERENCE, ABOVE_REFERENCE; null without a reference

  Appliance({
    required this.applianceId,
    required this.meterId,
    required this.applianceType,
    required this.ratedPowerW,
    required this.hoursPerDay,
    required this.estimatedDailyKwh,
    required this.estimatedMonthlyKwh,
    this.shareOfMonthPercent,
    this.reference,
    this.differencePercent,
    this.comparison,
  });

  factory Appliance.fromJson(Map<String, dynamic> j) {
    final c = j['comparison'] as Map<String, dynamic>?;
    return Appliance(
      applianceId: asInt(j['applianceId']),
      meterId: asInt(j['meterId']),
      applianceType: j['applianceType'] as String,
      ratedPowerW: asDouble(j['ratedPowerW']),
      hoursPerDay: asDouble(j['hoursPerDay']),
      estimatedDailyKwh: asDouble(j['estimatedDailyKwh']),
      estimatedMonthlyKwh: asDouble(j['estimatedMonthlyKwh']),
      shareOfMonthPercent: asDoubleOrNull(j['shareOfMonthPercent']),
      reference: j['reference'] == null ? null : ApplianceReference.fromJson(j['reference']),
      differencePercent: c == null ? null : asDoubleOrNull(c['differencePercent']),
      comparison: c?['status'] as String?,
    );
  }
}
