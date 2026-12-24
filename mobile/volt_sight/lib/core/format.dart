import 'package:intl/intl.dart';

// Numbers and dates always use English digits (0–9), also in Arabic (designs, 11.x).

final _kwh = NumberFormat('#,##0.0', 'en');
final _kwhExact = NumberFormat('#,##0.###', 'en');

/// Money: always 3 decimals (fils), e.g. 4.425
String fmtJd(num v) => v.toStringAsFixed(3);

/// Energy for display, 1 decimal with thousands separator, e.g. 18,452.3
String fmtKwh(num v) => _kwh.format(v);

/// Energy with up to 3 decimals, e.g. a meter reading 18452.3
String fmtKwhExact(num v) => _kwhExact.format(v);

/// Replace Arabic-Indic digits by English ones.
String latinDigits(String s) {
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  final b = StringBuffer();
  for (final ch in s.runes) {
    final i = arabic.indexOf(String.fromCharCode(ch));
    b.write(i >= 0 ? '$i' : String.fromCharCode(ch));
  }
  return b.toString();
}

/// e.g. "15 Dec 2026" / "15 ديسمبر 2026"
String fmtDate(DateTime d, String lang) =>
    latinDigits(DateFormat(lang == 'ar' ? 'd MMMM y' : 'd MMM y', lang).format(d));

/// e.g. "15 Dec" / "15 ديسمبر"
String fmtDayMonth(DateTime d, String lang) =>
    latinDigits(DateFormat(lang == 'ar' ? 'd MMMM' : 'd MMM', lang).format(d));

/// e.g. "December 2026"
String fmtMonthYear(DateTime d, String lang) => latinDigits(DateFormat('MMMM y', lang).format(d));

/// `YYYY-MM-DD` for query parameters.
String apiDate(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

bool sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
