import 'package:flutter/material.dart';

import '../../features/profile/services/profile_settings_service.dart';
import 'cresco_language.dart';

class CrescoLocaleController extends ChangeNotifier {
  CrescoLocaleController._();

  static final CrescoLocaleController instance = CrescoLocaleController._();

  final ProfileSettingsService _service = ProfileSettingsService.instance;

  Locale _locale = const Locale('en');
  bool _ready = false;

  Locale get locale => _locale;
  bool get ready => _ready;

  Future<void> initialize() async {
    if (_ready) return;
    final code = await _service.loadLanguageCode();
    _locale = CrescoLanguage.fromCode(code).locale;
    _ready = true;
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    final language = CrescoLanguage.fromCode(code);
    _locale = language.locale;
    await _service.saveLanguageCode(language.code);
    notifyListeners();
  }
}
