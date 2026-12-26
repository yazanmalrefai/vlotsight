import '../../core/json.dart';
import '../bill/bill_models.dart';

/// GET /api/meters/{id}/dashboard (contract 12).
class Dashboard {
  final double? todayKwh;
  final double monthKwh;
  final double? monthJd; // null when no tariff is in force
  final int monthDays;
  final NextTier? nextTier;
  final double? predictedKwh, predictedJd, lowJd, highJd; // null: not enough data
  final String? method;
  final double? lastMonthKwh, lastMonthJd;
  final bool lastMonthComplete;
  final DateTime? lastReadingAt;
  final int unreadNotifications;
  final String deviceStatus; // NOT_CONNECTED, WAITING, ONLINE, OFFLINE

  Dashboard({
    this.todayKwh,
    required this.monthKwh,
    this.monthJd,
    required this.monthDays,
    this.nextTier,
    this.predictedKwh,
    this.predictedJd,
    this.lowJd,
    this.highJd,
    this.method,
    this.lastMonthKwh,
    this.lastMonthJd,
    required this.lastMonthComplete,
    this.lastReadingAt,
    required this.unreadNotifications,
    required this.deviceStatus,
  });

  bool get hasForecast => predictedJd != null;
  bool get hasLastMonth => lastMonthKwh != null;

  factory Dashboard.fromJson(Map<String, dynamic> j) {
    final today = j['today'] as Map<String, dynamic>?;
    final t = j['monthToDate'] as Map<String, dynamic>;
    final f = j['forecast'] as Map<String, dynamic>?;
    final l = j['lastMonth'] as Map<String, dynamic>?;
    return Dashboard(
      todayKwh: asDoubleOrNull(today?['kwh']),
      monthKwh: asDouble(t['kwh']),
      monthJd: asDoubleOrNull(t['jd']),
      monthDays: asInt(t['days']),
      nextTier: j['nextTier'] == null ? null : NextTier.fromJson(j['nextTier']),
      predictedKwh: asDoubleOrNull(f?['predictedKwh']),
      predictedJd: asDoubleOrNull(f?['predictedJd']),
      lowJd: asDoubleOrNull(f?['lowJd']),
      highJd: asDoubleOrNull(f?['highJd']),
      method: f?['method'] as String?,
      lastMonthKwh: asDoubleOrNull(l?['kwh']),
      lastMonthJd: asDoubleOrNull(l?['jd']),
      lastMonthComplete: l?['isComplete'] as bool? ?? false,
      lastReadingAt: asTimeOrNull(j['lastReadingAt'])?.toLocal(),
      unreadNotifications: asInt(j['unreadNotifications']),
      deviceStatus: j['deviceStatus'] as String? ?? 'NOT_CONNECTED',
    );
  }
}
