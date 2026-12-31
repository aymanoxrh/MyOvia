import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/router/routes.dart';
import '../core/theme/app_theme.dart';

final routerProvider = Provider<GoRouter>((ref) => buildRouter(ref));

class MyoviaApp extends ConsumerWidget {
  const MyoviaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Myovia',
      debugShowCheckedModeBanner: false,

      theme: buildMyoviaTheme(),

      routerConfig: router,

      locale: const Locale('fr'),
      supportedLocales: const [Locale('fr')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}
