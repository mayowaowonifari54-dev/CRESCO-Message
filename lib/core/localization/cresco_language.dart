import 'package:flutter/material.dart';

class CrescoLanguage {
  const CrescoLanguage({
    required this.code,
    required this.locale,
    required this.nativeName,
    required this.englishName,
    required this.flag,
  });

  final String code;
  final Locale locale;
  final String nativeName;
  final String englishName;
  final String flag;

  static const List<CrescoLanguage> supported = <CrescoLanguage>[
    CrescoLanguage(code: 'en', locale: Locale('en'), nativeName: 'English', englishName: 'English', flag: 'EN'),
    CrescoLanguage(code: 'fr', locale: Locale('fr'), nativeName: 'Français', englishName: 'French', flag: 'FR'),
    CrescoLanguage(code: 'es', locale: Locale('es'), nativeName: 'Español', englishName: 'Spanish', flag: 'ES'),
    CrescoLanguage(code: 'pt', locale: Locale('pt'), nativeName: 'Português', englishName: 'Portuguese', flag: 'PT'),
    CrescoLanguage(code: 'ar', locale: Locale('ar'), nativeName: 'العربية', englishName: 'Arabic', flag: 'AR'),
    CrescoLanguage(code: 'hi', locale: Locale('hi'), nativeName: 'हिन्दी', englishName: 'Hindi', flag: 'HI'),
    CrescoLanguage(code: 'zh', locale: Locale('zh'), nativeName: '中文', englishName: 'Chinese', flag: 'ZH'),
    CrescoLanguage(code: 'ja', locale: Locale('ja'), nativeName: '日本語', englishName: 'Japanese', flag: 'JA'),
    CrescoLanguage(code: 'ko', locale: Locale('ko'), nativeName: '한국어', englishName: 'Korean', flag: 'KO'),
  ];

  static CrescoLanguage fromCode(String code) {
    return supported.firstWhere(
      (language) => language.code == code,
      orElse: () => supported.first,
    );
  }
}
