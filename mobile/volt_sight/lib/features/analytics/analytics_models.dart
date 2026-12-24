import '../../core/json.dart';

/// One bar of `GET .../analytics/chart` (contract 10.1).
class ChartPoint {
  final DateTime periodStart;
  final double? kwh; // null = unknown: leave a gap, never draw 0
  final double? costJd; // monthly / yearly only
  final bool isPartial; // today or the current month: drawn lighter

  /// Daily only: no reading that day, the value was spread (from consumption/daily).
  bool isInterpolated;

  ChartPoint(this.periodStart, this.kwh, this.costJd, this.isPartial, {this.isInterpolated = false});

  factory ChartPoint.fromJson(Map<String, dynamic> j) => ChartPoint(
    _start(j['periodStart'] as String),
    asDoubleOrNull(j['kwh']),
    asDoubleOrNull(j['costJd']),
    j['isPartial'] as bool? ?? false,
  );

  // "2026", "2026-12" or "2026-12-15".
  static DateTime _start(String s) {
    final p = s.split('-').map(int.parse).toList();
    return DateTime(p[0], p.length > 1 ? p[1] : 1, p.length > 2 ? p[2] : 1);
  }
}

class ChartData {
  final List<ChartPoint> points;
  final double totalKwh;
  final double? averageKwh;

  ChartData(this.points, this.totalKwh, this.averageKwh);

  factory ChartData.fromJson(Map<String, dynamic> j) => ChartData(
    asList(j['points'], ChartPoint.fromJson),
    asDouble(j['totalKwh']),
    asDoubleOrNull(j['averageKwh']),
  );

  /// The complete point with the most kWh, or null without data.
  ChartPoint? get highest {
    ChartPoint? best;
    for (final p in points) {
      if (p.kwh != null && !p.isPartial && (best == null || p.kwh! > best.kwh!)) best = p;
    }
    return best;
  }
}

class ComparePeriod {
  final DateTime from, to;
  final double kwh;
  final double? costJd, averageDailyKwh;
  final bool isComplete;

  ComparePeriod(this.from, this.to, this.kwh, this.costJd, this.averageDailyKwh, this.isComplete);

  factory ComparePeriod.fromJson(Map<String, dynamic> j) => ComparePeriod(
    asTime(j['from']),
    asTime(j['to']),
    asDouble(j['kwh']),
    asDoubleOrNull(j['costJd']),
    asDoubleOrNull(j['averageDailyKwh']),
    j['isComplete'] as bool,
  );
}

class Compare {
  final ComparePeriod a, b;
  final double differenceKwh;
  final double? differencePercent;
  final String trend; // UP, DOWN, SAME

  Compare(this.a, this.b, this.differenceKwh, this.differencePercent, this.trend);

  factory Compare.fromJson(Map<String, dynamic> j) => Compare(
    ComparePeriod.fromJson(j['periodA']),
    ComparePeriod.fromJson(j['periodB']),
    asDouble(j['differenceKwh']),
    asDoubleOrNull(j['differencePercent']),
    j['trend'] as String,
  );
}
