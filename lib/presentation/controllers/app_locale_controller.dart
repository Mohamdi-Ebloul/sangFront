import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppLocaleController extends ChangeNotifier {
  static const _storageKey = 'app_locale';

  final SharedPreferences prefs;

  late Locale _locale;

  AppLocaleController({required this.prefs}) {
    final savedCode = prefs.getString(_storageKey) ?? 'fr';
    _locale = Locale(savedCode == 'ar' ? 'ar' : 'fr');
  }

  Locale get locale => _locale;

  Future<void> setLocale(String languageCode) async {
    final normalizedCode = languageCode == 'ar' ? 'ar' : 'fr';
    if (_locale.languageCode == normalizedCode) {
      return;
    }

    _locale = Locale(normalizedCode);
    await prefs.setString(_storageKey, normalizedCode);
    notifyListeners();
  }
}