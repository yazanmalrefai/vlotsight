import '../../core/api/api_client.dart';
import '../../core/format.dart';
import '../../core/json.dart';
import 'bill_models.dart';

/// Bills (contract 9). All read-only, the calculator saves nothing.
class BillApi {
  BillApi(this._api);
  final ApiClient _api;

  Future<BillEstimate> current(int meterId) async =>
      BillEstimate.fromJson(await _api.get('/api/meters/$meterId/bill/current'));

  /// Newest first. Without [year]: the current year.
  Future<List<BillListItem>> history(int meterId, int year) async =>
      asList(await _api.get('/api/meters/$meterId/bills', query: {'year': year}),
          BillListItem.fromJson);

  Future<BillEstimate> bill(int billId) async =>
      BillEstimate.fromJson(await _api.get('/api/bills/$billId'));

  /// "What if I use [kwh] in a month?" `date` picks the month (and so the tariff).
  Future<BillEstimate> calculate(String categoryCode, double kwh, DateTime month) async =>
      BillEstimate.fromJson(await _api.post('/api/bills/calculate',
          body: {'categoryCode': categoryCode, 'kwh': kwh, 'date': apiDate(month)}));
}
