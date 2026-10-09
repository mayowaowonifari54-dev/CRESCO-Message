import 'package:flutter/material.dart';

import '../core/localization/cresco_locale_controller.dart';
import '../themes/app_theme.dart';
import 'router.dart';

class CrescoMessageApp extends StatelessWidget {
  const CrescoMessageApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: CrescoLocaleController.instance,
      builder: (context, child) {
        return MaterialApp.router(
          title: 'CRESCO Message',
          debugShowCheckedModeBanner: false,

          theme: CrescoTheme.light,
          darkTheme: CrescoTheme.dark,
          themeMode: ThemeMode.system,

          // Apply the currently selected language.
          locale: CrescoLocaleController.instance.locale,

          // Languages currently offered in CRESCO Message.
          supportedLocales: const [
            Locale('en'),
            Locale('fr'),
            Locale('es'),
            Locale('pt'),
            Locale('ar'),
            Locale('hi'),
            Locale('zh'),
            Locale('ja'),
            Locale('ko'),
          ],

          routerConfig: crescoRouter,
        );
      },
    );
  }
}