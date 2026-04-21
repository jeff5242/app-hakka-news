import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppSettings {
  const AppSettings({
    this.textScale = 1.0,
    this.themeMode = ThemeMode.system,
  });

  final double textScale;
  final ThemeMode themeMode;

  AppSettings copyWith({double? textScale, ThemeMode? themeMode}) {
    return AppSettings(
      textScale: textScale ?? this.textScale,
      themeMode: themeMode ?? this.themeMode,
    );
  }
}

class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier() : super(const AppSettings());

  void setTextScale(double scale) {
    state = state.copyWith(textScale: scale);
  }

  void setThemeMode(ThemeMode mode) {
    state = state.copyWith(themeMode: mode);
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  return SettingsNotifier();
});
