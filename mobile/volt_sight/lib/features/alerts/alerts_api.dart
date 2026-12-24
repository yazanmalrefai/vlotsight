import '../../core/api/api_client.dart';
import '../../core/json.dart';
import 'alert_models.dart';

/// Alert rules, alert history and notifications (contract 13).
class AlertsApi {
  AlertsApi(this._api);
  final ApiClient _api;

  Future<List<AlertRule>> rules(int meterId) async =>
      asList(await _api.get('/api/meters/$meterId/alert-rules'), AlertRule.fromJson);

  /// `threshold` is left out for ABOVE_FORECAST.
  Future<AlertRule> addRule(int meterId, String ruleType, double? threshold) async =>
      AlertRule.fromJson(await _api.post('/api/meters/$meterId/alert-rules', body: {
        'ruleType': ruleType,
        'thresholdValue': ?threshold,
        'isActive': true,
      }));

  /// Always sends both fields (contract 13.4).
  Future<AlertRule> updateRule(AlertRule rule, {double? threshold, required bool isActive}) async =>
      AlertRule.fromJson(await _api.put('/api/alert-rules/${rule.ruleId}', body: {
        'thresholdValue': threshold ?? rule.thresholdValue,
        'isActive': isActive,
      }));

  Future<void> deleteRule(int ruleId) => _api.delete('/api/alert-rules/$ruleId');

  Future<Paged<AppNotification>> notifications({required bool unreadOnly, int page = 1}) async =>
      Paged.fromJson(
        await _api.get('/api/notifications',
            query: {'unreadOnly': unreadOnly, 'page': page, 'pageSize': 50}),
        AppNotification.fromJson,
      );

  Future<int> unreadCount() async => asInt((await _api.get('/api/notifications/unread-count'))['count']);

  Future<void> markRead(int notificationId) => _api.post('/api/notifications/$notificationId/read');

  Future<void> markAllRead() => _api.post('/api/notifications/read-all');

  Future<Paged<AlertItem>> alerts({int? meterId, int page = 1}) async => Paged.fromJson(
        await _api.get('/api/alerts', query: {'meterId': meterId, 'page': page, 'pageSize': 50}),
        AlertItem.fromJson,
      );
}
