import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum ThemeModeOption { light, dark, system }

class AppTheme {
  final ThemeModeOption themeMode;
  final ThemeData lightTheme;
  final ThemeData darkTheme;

  AppTheme({
    required this.themeMode,
    required this.lightTheme,
    required this.darkTheme,
  });

  ThemeMode get themeModeValue {
    switch (themeMode) {
      case ThemeModeOption.light:
        return ThemeMode.light;
      case ThemeModeOption.dark:
        return ThemeMode.dark;
      case ThemeModeOption.system:
        return ThemeMode.system;
    }
  }
}

final themeProvider = StateNotifierProvider<ThemeNotifier, AppTheme>((ref) {
  return ThemeNotifier();
});

class ThemeNotifier extends StateNotifier<AppTheme> {
  ThemeNotifier() : super(_defaultTheme()) {
    _loadTheme();
  }

  static AppTheme _defaultTheme() {
    return AppTheme(
      themeMode: ThemeModeOption.system,
      lightTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
      ),
    );
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final themeModeIndex = prefs.getInt('theme_mode') ?? 2;
    state = AppTheme(
      themeMode: ThemeModeOption.values[themeModeIndex],
      lightTheme: state.lightTheme,
      darkTheme: state.darkTheme,
    );
  }

  Future<void> setThemeMode(ThemeModeOption mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('theme_mode', mode.index);
    state = AppTheme(
      themeMode: mode,
      lightTheme: state.lightTheme,
      darkTheme: state.darkTheme,
    );
  }
}

