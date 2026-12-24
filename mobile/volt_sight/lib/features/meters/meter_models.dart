import '../../core/json.dart';

class Meter {
  final int meterId;
  final String meterNumber, categoryCode;
  final String? nickname;
  final int companyId;
  final String companyCode, companyName;
  final String govCode, govNameEn, govNameAr;
  final bool isSimulated, hasHouseholdProfile;
  final double? lastReadingKwh;
  final DateTime? lastReadingAt;

  /// Meter simulator status: NOT_CONNECTED, WAITING, ONLINE, OFFLINE (contract 7.8).
  final String deviceStatus;

  Meter({
    required this.meterId,
    required this.meterNumber,
    required this.categoryCode,
    this.nickname,
    required this.companyId,
    required this.companyCode,
    required this.companyName,
    required this.govCode,
    required this.govNameEn,
    required this.govNameAr,
    required this.isSimulated,
    required this.hasHouseholdProfile,
    this.lastReadingKwh,
    this.lastReadingAt,
    this.deviceStatus = 'NOT_CONNECTED',
  });

  factory Meter.fromJson(Map<String, dynamic> j) {
    final c = j['company'] as Map<String, dynamic>;
    final g = j['governorate'] as Map<String, dynamic>;
    final r = j['lastReading'] as Map<String, dynamic>?;
    return Meter(
      meterId: asInt(j['meterId']),
      meterNumber: j['meterNumber'] as String,
      categoryCode: j['categoryCode'] as String,
      nickname: j['nickname'] as String?,
      companyId: asInt(c['companyId']),
      companyCode: c['code'] as String,
      companyName: c['name'] as String,
      govCode: g['govCode'] as String,
      govNameEn: g['nameEn'] as String,
      govNameAr: g['nameAr'] as String,
      isSimulated: j['isSimulated'] as bool,
      hasHouseholdProfile: j['hasHouseholdProfile'] as bool,
      lastReadingKwh: r == null ? null : asDouble(r['readingKwh']),
      lastReadingAt: r == null ? null : asTime(r['readingAt']).toLocal(),
      deviceStatus: j['deviceStatus'] as String? ?? 'NOT_CONNECTED',
    );
  }

  /// Nickname, or the meter number when there is none.
  String get displayName =>
      (nickname == null || nickname!.trim().isEmpty) ? meterNumber : nickname!;

  String govName(String lang) => lang == 'ar' ? govNameAr : govNameEn;
}

/// Answer of POST /api/meters.
class MeterCreated {
  final Meter meter;

  /// True when it was saved as non-subsidized because a subsidized meter exists (FR-07).
  final bool categoryAdjusted;

  MeterCreated(this.meter, this.categoryAdjusted);

  factory MeterCreated.fromJson(Map<String, dynamic> j) =>
      MeterCreated(Meter.fromJson(j['meter']), j['categoryAdjusted'] as bool);
}

class HouseholdProfile {
  final int? occupants;
  final double? areaM2;
  final bool? hasAc;
  final String? waterHeaterType, heatingType;

  HouseholdProfile({this.occupants, this.areaM2, this.hasAc, this.waterHeaterType, this.heatingType});

  factory HouseholdProfile.fromJson(Map<String, dynamic> j) => HouseholdProfile(
        occupants: asIntOrNull(j['occupants']),
        areaM2: asDoubleOrNull(j['areaM2']),
        hasAc: j['hasAc'] as bool?,
        waterHeaterType: j['waterHeaterType'] as String?,
        heatingType: j['heatingType'] as String?,
      );

  // Always send every field: a missing one is cleared on the server.
  Map<String, dynamic> toJson() => {
        'occupants': occupants,
        'areaM2': areaM2,
        'hasAc': hasAc,
        'waterHeaterType': waterHeaterType,
        'heatingType': heatingType,
      };
}

/// One entry of a lookup list (governorates, companies, categories).
class Lookup {
  final String code;
  final String nameEn, nameAr;
  final int? id; // companyId only

  Lookup(this.code, this.nameEn, this.nameAr, [this.id]);

  String name(String lang) => lang == 'ar' ? nameAr : nameEn;
}

class Lookups {
  final List<Lookup> governorates, companies, categories;
  Lookups(this.governorates, this.companies, this.categories);
}

/// GET /api/meters/{id}/device: is the meter simulator sending readings?
class DeviceStatus {
  final String status; // NOT_CONNECTED, WAITING, ONLINE, OFFLINE
  final DateTime? keyCreatedAt, lastReadingAt;
  final String? keyHint; // last 4 characters of the key

  DeviceStatus(this.status, this.keyCreatedAt, this.keyHint, this.lastReadingAt);

  factory DeviceStatus.fromJson(Map<String, dynamic> j) => DeviceStatus(
        j['status'] as String,
        asTimeOrNull(j['keyCreatedAt'])?.toLocal(),
        j['keyHint'] as String?,
        asTimeOrNull(j['lastReadingAt'])?.toLocal(),
      );
}

/// The full device key: shown once, never stored by the app.
class DeviceKey {
  final int meterId;
  final String deviceKey;
  final DateTime keyCreatedAt;

  DeviceKey(this.meterId, this.deviceKey, this.keyCreatedAt);

  factory DeviceKey.fromJson(Map<String, dynamic> j) => DeviceKey(
      asInt(j['meterId']), j['deviceKey'] as String, asTime(j['keyCreatedAt']).toLocal());
}
