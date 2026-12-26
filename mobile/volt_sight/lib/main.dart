import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/api/api_client.dart';
import 'core/config.dart';
import 'core/l10n.dart';
import 'core/storage.dart';
import 'core/theme.dart';
import 'features/alerts/alerts_api.dart';
import 'features/appliances/appliances_api.dart';
import 'features/analytics/analytics_api.dart';
import 'features/auth/auth_cubit.dart';
import 'features/bill/bill_api.dart';
import 'features/meters/meters_api.dart';
import 'features/meters/meters_cubit.dart';
import 'features/readings/readings_api.dart';
import 'features/settings/locale_cubit.dart';
import 'router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();

  final storage = AppStorage();
  final api = ApiClient(baseUrl: apiBaseUrl, storage: storage);
  final locale = LocaleCubit(storage);
  await locale.load();
  final auth = AuthCubit(api: api, storage: storage, locale: locale);
  final metersApi = MetersApi(api);
  final meters = MetersCubit(metersApi, storage);

  runApp(VoltSightApp(
    api: api,
    storage: storage,
    locale: locale,
    auth: auth,
    metersApi: metersApi,
    meters: meters,
  ));
}

class VoltSightApp extends StatefulWidget {
  const VoltSightApp({
    super.key,
    required this.api,
    required this.storage,
    required this.locale,
    required this.auth,
    required this.metersApi,
    required this.meters,
  });

  final ApiClient api;
  final AppStorage storage;
  final LocaleCubit locale;
  final AuthCubit auth;
  final MetersApi metersApi;
  final MetersCubit meters;

  @override
  State<VoltSightApp> createState() => _VoltSightAppState();
}

class _VoltSightAppState extends State<VoltSightApp> {
  late final GoRouter _router = buildRouter(widget.auth);

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: widget.api),
        RepositoryProvider.value(value: widget.storage),
        RepositoryProvider.value(value: widget.metersApi),
        RepositoryProvider(create: (_) => ReadingsApi(widget.api)),
        RepositoryProvider(create: (_) => BillApi(widget.api)),
        RepositoryProvider(create: (_) => AnalyticsApi(widget.api)),
        RepositoryProvider(create: (_) => AlertsApi(widget.api)),
        RepositoryProvider(create: (_) => AppliancesApi(widget.api)),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: widget.locale),
          BlocProvider.value(value: widget.auth),
          BlocProvider.value(value: widget.meters),
        ],
        child: BlocBuilder<LocaleCubit, String>(
          builder: (context, language) => MaterialApp.router(
            title: 'Voltsight',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.dark(language),
            locale: Locale(language),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            routerConfig: _router,
          ),
        ),
      ),
    );
  }
}
