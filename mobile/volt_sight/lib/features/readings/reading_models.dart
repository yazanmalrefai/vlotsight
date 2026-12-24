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
