import 'package:flutter_test/flutter_test.dart';
import 'package:volt_sight/core/validators.dart';
import 'package:volt_sight/l10n/app_localizations_en.dart';

void main() {
  final v = Validators(AppLocalizationsEn());

  test('mobile numbers follow the backend rule', () {
    expect(v.mobile('0791234567'), isNull);
    expect(v.mobile('+962781234567'), isNull);
    expect(v.mobile('0761234567'), isNotNull);
    expect(v.mobile('079123456'), isNotNull);
  });

  test('password needs 8-64 chars with a letter and a digit', () {
    expect(v.password('secret123'), isNull);
    expect(v.password('secret'), isNotNull);
    expect(v.password('12345678'), isNotNull);
    expect(v.password('abcdefgh'), isNotNull);
  });

  test('full name is 2-150 characters', () {
    expect(v.fullName('Al'), isNull);
    expect(v.fullName('A'), isNotNull);
  });
}
