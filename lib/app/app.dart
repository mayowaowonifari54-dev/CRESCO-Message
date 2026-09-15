import 'package:flutter/material.dart';

import '../themes/app_theme.dart';
import 'router.dart';

class CrescoMessageApp extends StatelessWidget {
  const CrescoMessageApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'CRESCO Message',
      debugShowCheckedModeBanner: false,
      theme: CrescoTheme.light,
      darkTheme: CrescoTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: crescoRouter,
    );
  }
}