// Renders the bill, analytics and forecast screens with sample data from the API contract,
// in English and Arabic, and fails on any layout error (e.g. a widget with an infinite size).
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:volt_sight/core/api/api_client.dart';
import 'package:volt_sight/core/storage.dart';
import 'package:volt_sight/features/alerts/alert_models.dart';
import 'package:volt_sight/features/alerts/alerts_api.dart';
import 'package:volt_sight/features/alerts/screens/alert_rules_screen.dart';
import 'package:volt_sight/features/alerts/screens/alerts_screen.dart';
import 'package:volt_sight/features/alerts/screens/rule_form_screen.dart';
import 'package:volt_sight/features/alerts/unread_cubit.dart';
import 'package:volt_sight/features/appliances/appliance_models.dart';
import 'package:volt_sight/features/appliances/appliances_api.dart';
import 'package:volt_sight/features/appliances/screens/appliance_form_screen.dart';
import 'package:volt_sight/features/appliances/screens/appliances_screen.dart';
import 'package:volt_sight/features/analytics/analytics_api.dart';
import 'package:volt_sight/features/auth/auth_cubit.dart';
import 'package:volt_sight/features/auth/auth_models.dart';
import 'package:volt_sight/features/profile/screens/account_screens.dart';
import 'package:volt_sight/features/profile/screens/profile_screen.dart';
import 'package:volt_sight/features/settings/locale_cubit.dart';
import 'package:volt_sight/features/analytics/screens/analytics_screen.dart';
import 'package:volt_sight/features/analytics/screens/forecast_screen.dart';
import 'package:volt_sight/features/bill/bill_api.dart';
import 'package:volt_sight/features/bill/screens/bill_calculator_screen.dart';
import 'package:volt_sight/features/bill/screens/bill_details_screen.dart';
import 'package:volt_sight/features/bill/screens/bill_screen.dart';
import 'package:volt_sight/features/home/home_screen.dart';
import 'package:volt_sight/features/home/home_widgets.dart';
import 'package:volt_sight/features/bill/screens/past_bills_screen.dart';
import 'package:volt_sight/features/meters/meter_models.dart';
import 'package:volt_sight/features/meters/meters_api.dart';
import 'package:volt_sight/features/meters/meters_cubit.dart';
import 'package:volt_sight/features/readings/readings_api.dart';
import 'package:volt_sight/l10n/app_localizations.dart';

final _bill = {
  'billId': 57,
  'meterId': 1,
  'periodStart': '2026-12-01',
  'periodEnd': '2026-12-31',
  'isProjection': false,
  'categoryCode': 'SUBSIDIZED',
  'tariff': {'versionId': 1, 'name': 'EMRC 2022'},
  'totalKwh': 420.0,
  'lines': [
    {'tierNo': 1, 'fromKwh': 0, 'toKwh': 300, 'kwh': 300.0, 'rateFils': 50, 'amountJd': 15.0},
    {'tierNo': 2, 'fromKwh': 300, 'toKwh': 600, 'kwh': 120.0, 'rateFils': 100, 'amountJd': 12.0},
  ],
  'energyJd': 27.0,
  'deductionJd': 2.0,
  'ceiling': {'applied': false, 'nonSubsidizedJd': 50.4},
  'otherCharges': [],
  'otherChargesJd': 0.0,
  'totalJd': 25.0,
  'nextTier': {'currentTierNo': 2, 'nextTierNo': 3, 'startsAfterKwh': 600, 'remainingKwh': 180.0, 'nextRateFils': 200},
  'disclaimer': 'Estimate – not an official bill',
};

Map<String, dynamic> _chart(String granularity, List<String> labels) => {
      'granularity': granularity,
      'points': [
        for (var i = 0; i < labels.length; i++)
          {
            'label': labels[i],
            'periodStart': labels[i],
            'kwh': i == 2 ? null : 8.0 + i % 4,
            'costJd': granularity == 'daily' ? null : 10.0 + i,
            'isPartial': i == labels.length - 1,
          },
      ],
      'totalKwh': 220.0,
      'averageKwh': 9.4,
    };

const _ac = {
  'applianceId': 11, 'meterId': 1, 'applianceType': 'AIR_CONDITIONER', 'ratedPowerW': 2100.0,
  'hoursPerDay': 6.0, 'estimatedDailyKwh': 12.6, 'estimatedMonthlyKwh': 378.0, 'shareOfMonthPercent': 61.2,
  'reference': {'refId': 3, 'brand': 'LG', 'model': 'Dual Inverter 1.5 ton', 'ratedPowerW': 1800.0},
  'comparison': {'differencePercent': 16.7, 'status': 'ABOVE_REFERENCE'},
};
const _fridge = {
  'applianceId': 12, 'meterId': 1, 'applianceType': 'REFRIGERATOR', 'ratedPowerW': 150.0,
  'hoursPerDay': 24.0, 'estimatedDailyKwh': 3.6, 'estimatedMonthlyKwh': 108.0, 'shareOfMonthPercent': null,
  'reference': null, 'comparison': null,
};

dynamic _answer(String path, Map<String, dynamic>? query) {
  if (path.endsWith('/bill/current') || path.startsWith('/api/bills/')) return _bill;
  if (path.endsWith('/bills')) {
    return [
      {'billId': 57, 'periodStart': '2026-12-01', 'totalKwh': 420.0, 'totalJd': 25.0, 'isComplete': false},
      {'billId': 49, 'periodStart': '2026-11-01', 'totalKwh': 298.4, 'totalJd': 12.92, 'isComplete': true},
    ];
  }
  if (path.endsWith('/dashboard')) {
    return {
      'today': {'kwh': 5.2},
      'monthToDate': {'kwh': 138.5, 'jd': 4.425, 'days': 15},
      'nextTier': {'currentTierNo': 1, 'nextTierNo': 2, 'startsAfterKwh': 160.0, 'remainingKwh': 21.5, 'nextRateFils': 72.0},
      'lastReadingAt': DateTime.now().toUtc().subtract(const Duration(minutes: 5)).toIso8601String(),
      'forecast': {'predictedKwh': 301.8, 'predictedJd': 13.18, 'lowJd': 11.42, 'highJd': 18.21, 'method': 'MODEL'},
      'lastMonth': {'kwh': 298.4, 'jd': 12.92, 'isComplete': true},
      'unreadNotifications': 0,
      'deviceStatus': 'ONLINE',
    };
  }
  if (path.endsWith('/analytics/chart')) {
    return switch (query?['granularity']) {
      'monthly' => _chart('monthly', [for (var m = 1; m <= 12; m++) '2026-${m.toString().padLeft(2, '0')}']),
      'yearly' => _chart('yearly', ['2025', '2026']),
      _ => _chart('daily', [for (var d = 1; d <= 25; d++) '2026-12-${d.toString().padLeft(2, '0')}']),
    };
  }
  if (path.endsWith('/consumption/daily')) {
    return [
      {'day': '2026-12-01', 'kwh': 9.0, 'isInterpolated': false},
      {'day': '2026-12-04', 'kwh': 9.0, 'isInterpolated': true},
    ];
  }
  if (path.endsWith('/readings')) return {'items': [], 'page': 1, 'pageSize': 50, 'totalCount': 51};
  if (path.endsWith('/analytics/compare')) {
    return {
      'periodA': {'from': '2026-12-01', 'to': '2026-12-14', 'kwh': 131.3, 'costJd': 4.065, 'averageDailyKwh': 9.379, 'isComplete': true},
      'periodB': {'from': '2026-11-01', 'to': '2026-11-14', 'kwh': 118.9, 'costJd': 3.445, 'averageDailyKwh': 8.493, 'isComplete': false},
      'differenceKwh': 12.4,
      'differencePercent': 10.43,
      'trend': 'UP',
    };
  }
  if (path.endsWith('/forecast')) {
    return {
      'asOf': '2026-12-14',
      'periodStart': '2026-12-01',
      'periodEnd': '2026-12-31',
      'monthToDateKwh': 131.3,
      'predicted': {'kwh': 301.8, 'jd': 13.18, 'tierNo': 2},
      'low': {'kwh': 268.4, 'jd': 11.42, 'tierNo': 1},
      'high': {'kwh': 352.1, 'jd': 18.21, 'tierNo': 2},
      'method': 'MODEL',
      'model': {'name': 'lightgbm'},
      'confidenceNote': 'In our tests, most months ended inside this range.',
      'billId': 58,
      'disclaimer': 'Estimate – not an official bill',
    };
  }
  if (path.endsWith('/unread-count')) return {'count': 2};
  if (path.endsWith('/appliances')) return [_ac, _fridge];
  if (path == '/api/lookups/appliance-references') {
    return [
      {'refId': 3, 'brand': 'LG', 'model': 'Dual Inverter 1.5 ton', 'ratedPowerW': 1800.0},
    ];
  }
  if (path.endsWith('/alert-rules')) {
    return [
      {'ruleId': 7, 'meterId': 1, 'ruleType': 'BUDGET_JD', 'thresholdValue': 12.0, 'isActive': true},
      {'ruleId': 8, 'meterId': 1, 'ruleType': 'KWH_LIMIT', 'thresholdValue': 300.0, 'isActive': false},
    ];
  }
  if (path == '/api/notifications') {
    return {
      'items': [
        {'notificationId': 140, 'alertId': 91, 'meterId': 1, 'meterNickname': 'Home', 'alertType': 'TIER_WARNING',
          'title': 'Only 19.4 kWh left before the next tier', 'body': 'Home (12/2026): 280.6 kWh used so far.',
          'isRead': false, 'createdAt': DateTime.now().toUtc().toIso8601String()},
        {'notificationId': 139, 'alertId': 90, 'meterId': 1, 'meterNickname': null, 'alertType': 'OLD_TYPE',
          'title': 'Something', 'body': '', 'isRead': true, 'createdAt': '2026-11-28T10:00:00+00:00'},
      ],
      'page': 1, 'pageSize': 50, 'totalCount': 2,
    };
  }
  if (path == '/api/alerts') {
    return {
      'items': [
        {'alertId': 91, 'ruleId': 8, 'meterId': 1, 'alertType': 'BUDGET_FORECAST', 'observedValue': 13.18,
          'expectedValue': 12.0, 'message': 'Your bill may pass your budget', 'triggeredAt': '2026-12-13T16:30:05+00:00'},
        {'alertId': 90, 'ruleId': null, 'meterId': 1, 'alertType': 'OLD_TYPE', 'observedValue': 5.0,
          'expectedValue': null, 'message': 'Demo alert', 'triggeredAt': '2026-12-01T16:30:05+00:00'},
      ],
      'page': 1, 'pageSize': 50, 'totalCount': 2,
    };
  }
  throw StateError('no sample for $path');
}

class _FakeClient implements ApiClient {
  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async => _answer(path, query);
  @override
  Future<dynamic> post(String path, {Object? body}) async => _bill;
  @override
  void Function()? onUnauthorized;
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

class _FakeMetersApi implements MetersApi {
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

class _FakeStorage implements AppStorage {
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

final _meter = Meter(
  meterId: 1,
  meterNumber: '12345678',
  categoryCode: 'SUBSIDIZED',
  nickname: 'Home',
  companyId: 1,
  companyCode: 'JEPCO',
  companyName: 'JEPCO',
  govCode: 'AM',
  govNameEn: 'Amman',
  govNameAr: 'عمان',
  isSimulated: true,
  hasHouseholdProfile: false,
  deviceStatus: 'ONLINE',
);

class _Meters extends MetersCubit {
  _Meters() : super(_FakeMetersApi(), _FakeStorage()) {
    emit(MetersState(loading: false, meters: [_meter], selectedId: 1));
  }
}

class _Auth extends AuthCubit {
  _Auth(ApiClient api, LocaleCubit locale) : super(api: api, storage: _FakeStorage(), locale: locale) {
    emit(Authenticated(UserProfile(
      userId: 1,
      fullName: 'Yamen Albashaireh',
      email: 'yamen@example.com',
      mobile: '0791234567',
      language: 'ar',
      role: 'ADMIN',
      consentAt: DateTime(2026, 12, 14),
    )));
  }
}

Future<void> _show(WidgetTester tester, Widget screen, String lang) async {
  final client = _FakeClient();
  await tester.binding.setSurfaceSize(const Size(360, 800));
  await tester.pumpWidget(MultiRepositoryProvider(
    providers: [
      RepositoryProvider<ApiClient>.value(value: client),
      RepositoryProvider(create: (_) => BillApi(client)),
      RepositoryProvider(create: (_) => AnalyticsApi(client)),
      RepositoryProvider(create: (_) => ReadingsApi(client)),
      RepositoryProvider(create: (_) => AlertsApi(client)),
      RepositoryProvider(create: (_) => AppliancesApi(client)),
    ],
    child: MultiBlocProvider(
      providers: [
        BlocProvider<MetersCubit>(create: (_) => _Meters()),
        BlocProvider<LocaleCubit>(create: (_) => LocaleCubit(_FakeStorage())),
        BlocProvider<AuthCubit>(create: (c) => _Auth(client, c.read<LocaleCubit>())),
        BlocProvider(create: (c) => UnreadCubit(c.read<AlertsApi>())..refresh()),
      ],
      child: MaterialApp(
        locale: Locale(lang),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(body: screen),
      ),
    ),
  ));
  await tester.pump(); // start loading
  await tester.pump(const Duration(milliseconds: 500)); // answers + debounce
  await tester.pump();
  expect(tester.takeException(), isNull, reason: '${screen.runtimeType} ($lang)');
}

void main() {
  setUpAll(() async => initializeDateFormatting());

  for (final lang in ['en', 'ar']) {
    testWidgets('home lays out ($lang)', (tester) async {
      await _show(tester, const HomeScreen(), lang);
      expect(find.byType(PaceCard), findsOneWidget);
      // Scroll down to the cards under the first screen, checking the layout on the way.
      for (final card in [WeekCard, TopApplianceCard, QuickActions]) {
        await tester.scrollUntilVisible(find.byType(card), 300, scrollable: find.byType(Scrollable).first);
        expect(tester.takeException(), isNull, reason: '$card ($lang)');
      }
    });

    testWidgets('bill screens lay out ($lang)', (tester) async {
      await _show(tester, const BillScreen(), lang);
      await _show(tester, const PastBillsScreen(meterId: 1), lang);
      await _show(tester, const BillDetailsScreen(billId: 57), lang);
      await _show(tester, const BillCalculatorScreen(categoryCode: 'SUBSIDIZED'), lang);
    });

    testWidgets('analytics tabs and forecast lay out ($lang)', (tester) async {
      await _show(tester, const AnalyticsScreen(), lang);
      for (final tab in lang == 'ar' ? ['شهري', 'سنوي', 'مقارنة'] : ['Monthly', 'Yearly', 'Compare']) {
        await tester.tap(find.text(tab));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.takeException(), isNull, reason: 'tab $tab');
      }
      await _show(tester, const ForecastScreen(meterId: 1), lang);
    });

    testWidgets('alert screens lay out ($lang)', (tester) async {
      await _show(tester, const AlertsScreen(), lang);
      await tester.tap(find.text(lang == 'ar' ? 'السجل' : 'History'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull, reason: 'history');
      await _show(tester, const AlertRulesScreen(meterId: 1), lang);
      await _show(tester, const RuleFormScreen(meterId: 1, types: ruleTypes), lang);
      await _show(tester, RuleFormScreen(rule: AlertRule(7, 1, 'TIER_WARNING', 20, true)), lang);
    });

    testWidgets('profile screens lay out ($lang)', (tester) async {
      await _show(tester, const ProfileScreen(), lang);
      await _show(tester, const PersonalDetailsScreen(), lang);
      await _show(tester, const ChangePasswordScreen(), lang);
      await _show(tester, const DeleteAccountScreen(), lang);
    });

    testWidgets('appliance screens lay out ($lang)', (tester) async {
      await _show(tester, const AppliancesScreen(meterId: 1), lang);
      await _show(tester, ApplianceDetailsScreen(appliance: Appliance.fromJson(_ac)), lang);
      await _show(tester, ApplianceDetailsScreen(appliance: Appliance.fromJson(_fridge)), lang);
      await _show(tester, const ApplianceFormScreen(meterId: 1), lang);
      await _show(tester, ApplianceFormScreen(appliance: Appliance.fromJson(_ac)), lang);
      // 07.4 the reference picker sheet.
      await tester.tap(find.byIcon(Icons.fact_check_outlined));
      await tester.pumpAndSettle();
      expect(find.text('LG Dual Inverter 1.5 ton'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'reference picker ($lang)');
    });
  }
}
