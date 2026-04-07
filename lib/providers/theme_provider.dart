import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Pre-defined Custom Color Palettes
const List<Color> appPaletteSeeds = [
  Color(0xFFC0392B), // Crimson Red (Default)
  Color(0xFF2980B9), // Ocean Blue
  Color(0xFF27AE60), // Forest Green
  Color(0xFF8E44AD), // Royal Purple
  Color(0xFFF39C12), // Amber
];

class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = false;
  int _colorIndex = 0;

  bool get isDarkMode => _isDarkMode;
  int get colorIndex => _colorIndex;

  ThemeProvider() {
    _loadFromPrefs();
  }

  ThemeData get currentTheme {
    Color seedColor = appPaletteSeeds[_colorIndex];
    
    return ThemeData(
      useMaterial3: true,
      brightness: _isDarkMode ? Brightness.dark : Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: seedColor,
        brightness: _isDarkMode ? Brightness.dark : Brightness.light,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        )
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _isDarkMode ? Colors.grey[900] : Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey.shade400),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey.shade400),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: seedColor, width: 2),
        ),
      ),
    );
  }

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    _saveToPrefs();
    notifyListeners();
  }

  void setColorIndex(int index) {
    if (index >= 0 && index < appPaletteSeeds.length) {
      _colorIndex = index;
      _saveToPrefs();
      notifyListeners();
    }
  }

  void _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool('isDarkMode') ?? false;
    _colorIndex = prefs.getInt('colorIndex') ?? 0;
    notifyListeners();
  }

  void _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', _isDarkMode);
    await prefs.setInt('colorIndex', _colorIndex);
  }
}
