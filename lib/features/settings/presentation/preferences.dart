import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AeroPreferences {
  const AeroPreferences({this.themeMode = ThemeMode.system, this.locale});
  final ThemeMode themeMode;
  final Locale? locale;
  AeroPreferences copyWith(
          {ThemeMode? themeMode, Locale? locale, bool systemLocale = false}) =>
      AeroPreferences(
          themeMode: themeMode ?? this.themeMode,
          locale: systemLocale ? null : locale ?? this.locale);
}

class PreferencesNotifier extends StateNotifier<AeroPreferences> {
  PreferencesNotifier() : super(const AeroPreferences()) {
    _load();
  }
  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final theme = p.getString('theme');
    final locale = p.getString('locale');
    state = AeroPreferences(
        themeMode: ThemeMode.values.where((e) => e.name == theme).firstOrNull ??
            ThemeMode.system,
        locale: locale == null ? null : Locale(locale));
  }

  Future<void> theme(ThemeMode value) async {
    state = state.copyWith(themeMode: value);
    (await SharedPreferences.getInstance()).setString('theme', value.name);
  }

  Future<void> language(String? value) async {
    state = state.copyWith(
        locale: value == null ? null : Locale(value),
        systemLocale: value == null);
    final p = await SharedPreferences.getInstance();
    if (value == null) {
      await p.remove('locale');
    } else {
      await p.setString('locale', value);
    }
  }
}

final preferencesProvider =
    StateNotifierProvider<PreferencesNotifier, AeroPreferences>(
        (_) => PreferencesNotifier());
