import 'package:flutter/material.dart';

class AppThemeProvider {
  static ValueNotifier<ThemeMode> themeModeNotifier = ValueNotifier(
    ThemeMode.light,
  );

  static bool get isDarkMode => themeModeNotifier.value == ThemeMode.dark;
  static void toggleTheme(bool isDark) {
    themeModeNotifier.value = isDark ? ThemeMode.dark : ThemeMode.light;
  }
}
