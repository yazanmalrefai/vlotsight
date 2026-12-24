import '../../core/json.dart';

class DailyKwh {
  final DateTime day;
  final double kwh;

  /// No reading that day: the value was spread from the readings around it.
  final bool isInterpolated;

  DailyKwh(this.day, this.kwh, this.isInterpolated);

  factory DailyKwh.fromJson(Map<String, dynamic> j) =>
      DailyKwh(asTime(j['day']), asDouble(j['kwh']), j['isInterpolated'] as bool);
}

/// One meter reading (cumulative kWh). Readings come from the meter simulator.
class Reading {
  final int readingId;
  final double readingKwh;
  final DateTime readingAt;
  final String source; // SIMULATED or MANUAL
  final bool isReplacement; // first reading of a new meter

  Reading(this.readingId, this.readingKwh, this.readingAt, this.source, this.isReplacement);

  factory Reading.fromJson(Map<String, dynamic> j) => Reading(
        asInt(j['readingId']),
        asDouble(j['readingKwh']),
        asTime(j['readingAt']).toLocal(),
        j['source'] as String,
        j['isReplacement'] as bool,
      );
}

/// Answer of the demo history (POST .../readings/simulate).
class SimulateResult {
  final int generatedCount;
  final DateTime from, to;
  final double averageDailyKwh;

  SimulateResult(this.generatedCount, this.from, this.to, this.averageDailyKwh);

  factory SimulateResult.fromJson(Map<String, dynamic> j) => SimulateResult(asInt(j['generatedCount']),
      asTime(j['from']), asTime(j['to']), asDouble(j['averageDailyKwh']));
}
