import 'package:beninconnect/app/router/app_router.dart';
import 'package:beninconnect/core/theme/app_theme.dart';
import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/features/app_updates/presentation/widgets/update_gate.dart';
import 'package:beninconnect/features/preferences/presentation/controllers/preferences_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Racine de l'application.
class BeninConnectApp extends ConsumerWidget {
  const BeninConnectApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'BéninConnect',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ref.watch(themeModeProvider),
      routerConfig: ref.watch(appRouterProvider),
      scaffoldMessengerKey: AppToast.messengerKey,
      locale: const Locale('fr'),
      supportedLocales: const [Locale('fr')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => UpdateGate(child: child ?? const SizedBox.shrink()),
    );
  }
}
