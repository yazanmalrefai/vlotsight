// Small helpers for reading API JSON (see API-Contract §17).

double asDouble(dynamic v) => (v as num).toDouble();
double? asDoubleOrNull(dynamic v) => v == null ? null : (v as num).toDouble();
int asInt(dynamic v) => (v as num).toInt();
int? asIntOrNull(dynamic v) => v == null ? null : (v as num).toInt();
DateTime asTime(dynamic v) => DateTime.parse(v as String);
DateTime? asTimeOrNull(dynamic v) => v == null ? null : DateTime.parse(v as String);

List<T> asList<T>(dynamic v, T Function(Map<String, dynamic>) f) =>
    (v as List).map((e) => f(e as Map<String, dynamic>)).toList();

/// A paged list: `{items, page, pageSize, totalCount}`.
class Paged<T> {
  final List<T> items;
  final int page, pageSize, totalCount;

  Paged(this.items, this.page, this.pageSize, this.totalCount);

  factory Paged.fromJson(Map<String, dynamic> j, T Function(Map<String, dynamic>) f) =>
      Paged(asList(j['items'], f), asInt(j['page']), asInt(j['pageSize']), asInt(j['totalCount']));

  bool get hasMore => page * pageSize < totalCount;
}
