import 'dart:ui';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsState extends Equatable {
  const SettingsState({required this.locale, required this.themeMode});

  final Locale locale;
  final ThemeMode themeMode;

  bool get isArabic => locale.languageCode == 'ar';

  SettingsState copyWith({Locale? locale, ThemeMode? themeMode}) => SettingsState(
        locale: locale ?? this.locale,
        themeMode: themeMode ?? this.themeMode,
      );

  @override
  List<Object?> get props => [locale, themeMode];
}

/// Language + appearance preferences, persisted on device.
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._prefs) : super(_initial(_prefs));

  final SharedPreferences _prefs;
  static const _kLocale = 'settings.locale';
  static const _kTheme = 'settings.theme';

  static SettingsState _initial(SharedPreferences prefs) {
    final saved = prefs.getString(_kLocale);
    final device = PlatformDispatcher.instance.locale.languageCode;
    final code = saved ?? (device == 'ar' ? 'ar' : 'en');
    final theme = ThemeMode.values.firstWhere(
      (m) => m.name == prefs.getString(_kTheme),
      orElse: () => ThemeMode.light,
    );
    return SettingsState(locale: Locale(code), themeMode: theme);
  }

  Future<void> setLocale(Locale locale) async {
    emit(state.copyWith(locale: locale));
    await _prefs.setString(_kLocale, locale.languageCode);
  }

  Future<void> toggleLocale() =>
      setLocale(Locale(state.isArabic ? 'en' : 'ar'));

  Future<void> setThemeMode(ThemeMode mode) async {
    emit(state.copyWith(themeMode: mode));
    await _prefs.setString(_kTheme, mode.name);
  }
}
