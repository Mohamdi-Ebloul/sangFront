import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppLocale {
  Locale locale;

  AppLocale(this.locale);

  Map<String, String> _loadedLocalizedValues = {};

  static AppLocale of(BuildContext context) {
    return Localizations.of(context, AppLocale);
  }

  Future loadLang() async {
    final langCode = locale.languageCode;
    final candidates = <String>[
      'Images/lang/$langCode.json',
      'images/lang/$langCode.json',
    ];

    String? langFile;
    for (final path in candidates) {
      try {
        langFile = await rootBundle.loadString(path);
        break;
      } on FlutterError {
        // Try next path candidate.
      }
    }

    if (langFile == null || langFile.trim().isEmpty) {
      _loadedLocalizedValues = {};
      return;
    }

    Map<String, dynamic> loadedValues = jsonDecode(langFile);
    _loadedLocalizedValues =
        loadedValues.map((key, value) => MapEntry(key, value.toString()));
  }

  String? getTranslated(String key) {
    return _loadedLocalizedValues[key] ?? key;
  }

  static const LocalizationsDelegate<AppLocale> delegate = _AppLocalDelegate();
}

class _AppLocalDelegate extends LocalizationsDelegate<AppLocale> {
  const _AppLocalDelegate();
  @override
  bool isSupported(Locale locale) {
    return ["fr", "ar"].contains(locale.languageCode);
  }

  @override
  Future<AppLocale> load(Locale locale) async {
    AppLocale appLocale = AppLocale(locale);
    await appLocale.loadLang();
    return appLocale;
  }

  @override
  bool shouldReload(_AppLocalDelegate old) => false;
}

String? getLang(BuildContext context, String key) {
  return AppLocale.of(context).getTranslated(key);
}
