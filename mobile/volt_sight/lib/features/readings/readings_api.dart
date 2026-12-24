import '../../core/api/api_client.dart';
import '../../core/format.dart';
import '../../core/json.dart';
import 'reading_models.dart';

/// Readings are read-only in the app (contract 8). Only demo history can create them.
class ReadingsApi {
  ReadingsApi(this._api);
  final ApiClient _api;

  Future<Paged<Reading>> readings(int meterId, {DateTime? from, DateTime? to, int page = 1}) async =>
      Paged.fromJson(
        await _api.get('/api/meters/$meterId/readings', query: {
          'from': from == null ? null : apiDate(from),
          'to': to == null ? null : apiDate(to),
          'page': page,
          'pageSize': 50,
        }),
        Reading.fromJson,
      );

  /// Demo meters only: fills `days` of past readings (1–365), profile LOW / TYPICAL / HIGH.
  Future<SimulateResult> simulate(int meterId, int days, String profile) async =>
      SimulateResult.fromJson(await _api.post('/api/meters/$meterId/readings/simulate',
          body: {'days': days, 'profile': profile}));
}
