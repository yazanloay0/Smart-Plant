import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final localeProvider = StateNotifierProvider<LocaleNotifier, Locale>(
  (ref) => LocaleNotifier(),
);

class LocaleNotifier extends StateNotifier<Locale> {
  LocaleNotifier() : super(const Locale('ar')) {
    _loadLocale();
  }

  static const String _localeKey = 'app_language';

  Future<void> _loadLocale() async {
    final prefs = await SharedPreferences.getInstance();

    final savedLanguage = prefs.getString(_localeKey);

    if (savedLanguage == 'ar' || savedLanguage == 'en') {
      state = Locale(savedLanguage!);
    }
  }

  Future<void> changeLocale(String languageCode) async {
    if (languageCode != 'ar' && languageCode != 'en') {
      return;
    }

    state = Locale(languageCode);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localeKey, languageCode);
  }
}
