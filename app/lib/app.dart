import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/data/local_providers.dart';
import 'core/domain/models.dart';
import 'core/router/app_router.dart';
import 'core/theme/elokent_theme.dart';
import 'core/widgets/launch_splash.dart';
import 'l10n/generated/app_localizations.dart';

class ElokentApp extends ConsumerWidget {
  const ElokentApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final theme = ref.watch(preferencesProvider).valueOrNull?.theme;

    return MaterialApp.router(
      title: 'Elokent',
      debugShowCheckedModeBanner: false,
      themeMode: theme == AppTheme.dark ? ThemeMode.dark : ThemeMode.light,
      theme: ElokentTheme.light(),
      darkTheme: ElokentTheme.dark(),
      locale: const Locale('fr'),
      supportedLocales: const [Locale('fr')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
      builder: (context, child) => LaunchSplash(child: child!),
    );
  }
}
