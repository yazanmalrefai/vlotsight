import '../../core/json.dart';

class AlertRule {
  final int ruleId, meterId;
  final String ruleType; // KWH_LIMIT, BUDGET_JD, TIER_WARNING, ABOVE_FORECAST
  final double? thresholdValue;
  final bool isActive;

  AlertRule(this.ruleId, this.meterId, this.ruleType, this.thresholdValue, this.isActive);

  factory AlertRule.fromJson(Map<String, dynamic> j) => AlertRule(asInt(j['ruleId']),
      asInt(j['meterId']), j['ruleType'] as String, asDoubleOrNull(j['thresholdValue']),
      j['isActive'] as bool);
}

/// The four rule types, in the order the app shows them.
const ruleTypes = ['BUDGET_JD', 'TIER_WARNING', 'ABOVE_FORECAST', 'KWH_LIMIT'];

/// One row of the notification list (contract 13.7). Title and body are in the user's language.
class AppNotification {
  final int notificationId, meterId;
  final String? meterNickname;
  final String alertType, title, body;
  final bool isRead;
  final DateTime createdAt;

  AppNotification(this.notificationId, this.meterId, this.meterNickname, this.alertType, this.title,
      this.body, this.isRead, this.createdAt);

  factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(
        asInt(j['notificationId']),
        asInt(j['meterId']),
        j['meterNickname'] as String?,
        j['alertType'] as String? ?? '',
        j['title'] as String? ?? '',
        j['body'] as String? ?? '',
        j['isRead'] as bool,
        asTime(j['createdAt']).toLocal(),
      );
}

/// One row of the alert history (contract 13.6): the numbers behind an alert.
class AlertItem {
  final int alertId, meterId;
  final String alertType, message;
  final double? observedValue, expectedValue;
  final DateTime triggeredAt;

  AlertItem(this.alertId, this.meterId, this.alertType, this.message, this.observedValue,
      this.expectedValue, this.triggeredAt);

  factory AlertItem.fromJson(Map<String, dynamic> j) => AlertItem(
        asInt(j['alertId']),
        asInt(j['meterId']),
        j['alertType'] as String? ?? '',
        j['message'] as String? ?? '',
        asDoubleOrNull(j['observedValue']),
        asDoubleOrNull(j['expectedValue']),
        asTime(j['triggeredAt']).toLocal(),
      );
}
