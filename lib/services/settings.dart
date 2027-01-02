import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Current theme mode (light by default). Listened to by the app root.
final ValueNotifier<ThemeMode> themeModeNotifier =
    ValueNotifier<ThemeMode>(ThemeMode.light);

/// Loads the saved theme choice at startup.
Future<void> loadThemeMode() async {
  final prefs = await SharedPreferences.getInstance();
  final dark = prefs.getBool('dark_mode') ?? false;
  themeModeNotifier.value = dark ? ThemeMode.dark : ThemeMode.light;
}

/// Switches between light and dark, and saves the choice.
Future<void> toggleThemeMode() async {
  final dark = themeModeNotifier.value != ThemeMode.dark;
  themeModeNotifier.value = dark ? ThemeMode.dark : ThemeMode.light;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool('dark_mode', dark);
}
