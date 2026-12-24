import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import 'core/api/api_client.dart';
import 'core/config.dart';
import 'core/l10n.dart';
import 'core/storage.dart';
import 'core/theme.dart';
import 'features/auth/auth_cubit.dart';
import 'features/settings/locale_cubit.dart';
import 'router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = AppStorage();
  final api = ApiClient(baseUrl: apiBaseUrl, storage: storage);
  final locale = LocaleCubit(storage);
  await locale.load();
  final auth = AuthCubit(api: api, storage: storage, locale: locale);

  runApp(VoltSightApp(api: api, storage: storage, locale: locale, auth: auth));
}

class VoltSightApp extends StatefulWidget {
  const VoltSightApp({
    super.key,
    required this.api,
    required this.storage,
    required this.locale,
    required this.auth,
  });

  final ApiClient api;
  final AppStorage storage;
  final LocaleCubit locale;
  final AuthCubit auth;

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
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: widget.locale),
          BlocProvider.value(value: widget.auth),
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
