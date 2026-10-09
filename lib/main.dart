import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

import 'app/app.dart';
import 'core/localization/cresco_locale_controller.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Use normal browser paths instead of #/hash routes.
  // This preserves the URL structure required by Firebase email-link auth.
  usePathUrlStrategy();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Load the user's saved language preference before showing the app.
  await CrescoLocaleController.instance.initialize();

  runApp(const CrescoMessageApp());
}