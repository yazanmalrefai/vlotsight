import '../../core/api/api_client.dart';
import '../../core/format.dart';
import '../../core/json.dart';
import '../bill/bill_models.dart';
import '../readings/reading_models.dart';
import 'analytics_models.dart';

/// Charts, compare and forecast (contract 8.5, 10 and 11).
class AnalyticsApi {
  AnalyticsApi(this._api);
  final ApiClient _api;

  /// [granularity]: daily, monthly or yearly. Without dates the API picks the usual period.
  Future<ChartData> chart(int meterId, String granularity, {DateTime? from, DateTime? to}) async =>
      ChartData.fromJson(
        await _api.get(
          '/api/meters/$meterId/analytics/chart',
          query: {
            'granularity': granularity,
            'from': from == null ? null : apiDate(from),
            'to': to == null ? null : apiDate(to),
          },
        ),
      );

  /// Days of the current month that have data (with `isInterpolated`).
  Future<List<DailyKwh>> dailyThisMonth(int meterId) async =>
      asList(await _api.get('/api/meters/$meterId/consumption/daily'), DailyKwh.fromJson);

  /// A preset (THIS_MONTH_VS_LAST_MONTH, THIS_MONTH_VS_SAME_MONTH_LAST_YEAR) or the four dates.
  /// Never both.
  Future<Compare> compare(
    int meterId, {
    String? preset,
    DateTime? aFrom,
    DateTime? aTo,
    DateTime? bFrom,
    DateTime? bTo,
  }) async => Compare.fromJson(
    await _api.get(
      '/api/meters/$meterId/analytics/compare',
      query: preset != null
          ? {'preset': preset}
          : {'aFrom': apiDate(aFrom!), 'aTo': apiDate(aTo!), 'bFrom': apiDate(bFrom!), 'bTo': apiDate(bTo!)},
    ),
  );

  Future<Forecast> forecast(int meterId) async =>
      Forecast.fromJson(await _api.get('/api/meters/$meterId/forecast'));
}
