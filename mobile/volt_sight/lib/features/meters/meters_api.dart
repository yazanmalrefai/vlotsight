import '../../core/api/api_client.dart';
import '../../core/api/api_error.dart';
import '../../core/json.dart';
import 'meter_models.dart';

/// Meters, household profile and lookups (API-Contract §6, §7).
class MetersApi {
  MetersApi(this._api);
  final ApiClient _api;

  Future<List<Meter>> meters() async => asList(await _api.get('/api/meters'), Meter.fromJson);

  Future<MeterCreated> addMeter({
    required String meterNumber,
    required int companyId,
    required String govCode,
    required String categoryCode,
    String? nickname,
    required bool isSimulated,
  }) async =>
      MeterCreated.fromJson(await _api.post('/api/meters', body: {
        'meterNumber': meterNumber,
        'companyId': companyId,
        'govCode': govCode,
        'categoryCode': categoryCode,
        'nickname': nickname,
        'isSimulated': isSimulated,
      }));

  Future<Meter> editMeter(
    int meterId, {
    required String meterNumber,
    required int companyId,
    required String govCode,
    required String categoryCode,
    String? nickname,
  }) async =>
      Meter.fromJson(await _api.put('/api/meters/$meterId', body: {
        'meterNumber': meterNumber,
        'companyId': companyId,
        'govCode': govCode,
        'categoryCode': categoryCode,
        'nickname': nickname,
      }));

  Future<void> deleteMeter(int meterId) => _api.delete('/api/meters/$meterId');

  /// Returns null when the profile was never filled in (404 HOUSEHOLD_PROFILE_NOT_FOUND).
  Future<HouseholdProfile?> householdProfile(int meterId) async {
    try {
      return HouseholdProfile.fromJson(await _api.get('/api/meters/$meterId/household-profile'));
    } on ApiError catch (e) {
      if (e.code == 'HOUSEHOLD_PROFILE_NOT_FOUND') return null;
      rethrow;
    }
  }

  Future<HouseholdProfile> saveHouseholdProfile(int meterId, HouseholdProfile p) async =>
      HouseholdProfile.fromJson(
          await _api.put('/api/meters/$meterId/household-profile', body: p.toJson()));

  // ── Meter simulator connection (contract 7.8) ──

  Future<DeviceStatus> deviceStatus(int meterId) async =>
      DeviceStatus.fromJson(await _api.get('/api/meters/$meterId/device'));

  /// Creates or replaces the key. The old key stops working at once.
  Future<DeviceKey> createDeviceKey(int meterId) async =>
      DeviceKey.fromJson(await _api.post('/api/meters/$meterId/device/key'));

  Future<void> disconnectDevice(int meterId) => _api.delete('/api/meters/$meterId/device');

  // Lookups are kept in memory for the session.
  Lookups? _lookups;

  Future<Lookups> lookups() async {
    if (_lookups != null) return _lookups!;
    final results = await Future.wait([
      _api.get('/api/lookups/governorates'),
      _api.get('/api/lookups/companies'),
      _api.get('/api/lookups/categories'),
    ]);
    return _lookups = Lookups(
      asList(results[0], (j) => Lookup(j['govCode'], j['nameEn'], j['nameAr'])),
      asList(results[1], (j) => Lookup(j['code'], j['name'], j['name'], asInt(j['companyId']))),
      asList(results[2], (j) => Lookup(j['categoryCode'], j['nameEn'], j['nameAr'])),
    );
  }
}
