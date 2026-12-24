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
