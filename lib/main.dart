import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'config/app_brand.dart';
import 'l10n/app_localizations.dart';
import 'screens/home_screen.dart';
import 'services/analytics_service.dart';
import 'services/review_prompt_service.dart';
import 'state/app_controller.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AnalyticsService.init();
  // Count this launch once; review prompts never fire on session 1.
  await ReviewPromptService.instance.recordSessionStart();
  final controller = AppController();
  await controller.init();
  runApp(CrossStitchApp(controller: controller));
}

class CrossStitchApp extends StatelessWidget {
  const CrossStitchApp({
    super.key,
    required this.controller,
    this.locale,
    this.homeOverride,
  });

  final AppController controller;
  final Locale? locale;
  final Widget? homeOverride;

  /// 8 supported languages from Day One (NO Russian).
  static const List<Locale> appSupportedLocales = [
    Locale('en'),
    Locale('de'),
    Locale('fr'),
    Locale('es'),
    Locale('pt', 'BR'),
    Locale('it'),
    Locale('ko'),
    Locale('ja'),
  ];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: AppBrand.displayName,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: controller.themeMode,
          locale: locale,
          supportedLocales: appSupportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: homeOverride ?? HomeScreen(controller: controller),
        );
      },
    );
  }
}
