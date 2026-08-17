import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../theme/app_theme.dart';

const _accentColorPrefKey = 'accent_color_name';
const _themeModePrefKey = 'theme_mode';
const _defaultAccentName = 'Indigo';

enum AppThemeMode { system, light, dark }

extension AppThemeModeX on AppThemeMode {
  ThemeMode toThemeMode() {
    switch (this) {
      case AppThemeMode.light:
        return ThemeMode.light;
      case AppThemeMode.dark:
        return ThemeMode.dark;
      case AppThemeMode.system:
        return ThemeMode.system;
    }
  }

  String get label {
    switch (this) {
      case AppThemeMode.light:
        return 'Light';
      case AppThemeMode.dark:
        return 'Dark';
      case AppThemeMode.system:
        return 'System';
    }
  }
}

class AppSettings {
  final String accentName;
  final AppThemeMode themeMode;

  const AppSettings({
    required this.accentName,
    required this.themeMode,
  });

  Color get seedColor => AppTheme.accentPresets[accentName] ??
      AppTheme.accentPresets[_defaultAccentName]!;

  AppSettings copyWith({String? accentName, AppThemeMode? themeMode}) {
    return AppSettings(
      accentName: accentName ?? this.accentName,
      themeMode: themeMode ?? this.themeMode,
    );
  }
}

class AppSettingsNotifier extends StateNotifier<AppSettings> {
  AppSettingsNotifier()
      : super(const AppSettings(
          accentName: _defaultAccentName,
          themeMode: AppThemeMode.system,
        )) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final savedAccent = prefs.getString(_accentColorPrefKey) ?? _defaultAccentName;
    final savedThemeMode = prefs.getString(_themeModePrefKey) ?? AppThemeMode.system.name;

    state = AppSettings(
      accentName: AppTheme.accentPresets.containsKey(savedAccent)
          ? savedAccent
          : _defaultAccentName,
      themeMode: AppThemeMode.values.firstWhere(
        (mode) => mode.name == savedThemeMode,
        orElse: () => AppThemeMode.system,
      ),
    );
  }

  Future<void> setAccentName(String accentName) async {
    if (!AppTheme.accentPresets.containsKey(accentName)) return;
    state = state.copyWith(accentName: accentName);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_accentColorPrefKey, accentName);
  }

  Future<void> setThemeMode(AppThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeModePrefKey, mode.name);
  }

  Future<void> resetToDefaults() async {
    state = const AppSettings(
      accentName: _defaultAccentName,
      themeMode: AppThemeMode.system,
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_accentColorPrefKey);
    await prefs.remove(_themeModePrefKey);
  }
}

final settingsProvider =
    StateNotifierProvider<AppSettingsNotifier, AppSettings>(
  (ref) => AppSettingsNotifier(),
);
