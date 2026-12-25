import '../../core/api/api_client.dart';
import '../../core/json.dart';
import 'appliance_models.dart';

/// Appliances of a meter and the reference models (contract 6.4 and 14).
class AppliancesApi {
  AppliancesApi(this._api);
  final ApiClient _api;

  Future<List<Appliance>> list(int meterId) async =>
      asList(await _api.get('/api/meters/$meterId/appliances'), Appliance.fromJson);

  Future<List<ApplianceReference>> references(String type) async => asList(
      await _api.get('/api/lookups/appliance-references', query: {'type': type}),
      ApplianceReference.fromJson);

  /// [power] can be left out when a reference is chosen: the server uses the reference's power.
  Map<String, dynamic> _body(String type, int? refId, double? power, double hours) => {
        'applianceType': type,
        'refId': ?refId,
        'ratedPowerW': ?power,
        'hoursPerDay': hours,
      };

  Future<Appliance> add(int meterId, String type, int? refId, double? power, double hours) async =>
      Appliance.fromJson(
          await _api.post('/api/meters/$meterId/appliances', body: _body(type, refId, power, hours)));

  Future<Appliance> update(int applianceId, String type, int? refId, double? power, double hours) async =>
      Appliance.fromJson(
          await _api.put('/api/appliances/$applianceId', body: _body(type, refId, power, hours)));

  Future<void> delete(int applianceId) => _api.delete('/api/appliances/$applianceId');
}
