import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

import 'app/app.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Use normal browser paths instead of #/hash routes.
  //
  // This is important for Firebase email-link authentication because
  // Firebase needs to return to a real URL such as:
  //
  // /auth/signup/email/verification?apiKey=...&oobCode=...
  //
  // instead of:
  //
  // /#/auth/signup/email/verification?...
  usePathUrlStrategy();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const CrescoMessageApp());
}