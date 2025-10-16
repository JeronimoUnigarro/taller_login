import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData get light => ThemeData(
        // Paleta pastel suave
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFA7D8DE)),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          backgroundColor: Color(0xFFB8A1E3),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 2,
          margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        listTileTheme: const ListTileThemeData(
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          iconColor: Color(0xFF7EA6B7),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
          filled: true,
          fillColor: Color(0xFFF0F4F8),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFB8A1E3),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFFA7D8DE),
          foregroundColor: Colors.white,
        ),
        chipTheme: ChipThemeData(
          backgroundColor: const Color(0xFFEAF2F8),
          selectedColor: const Color(0xFFB8E0D2),
          labelStyle: const TextStyle(color: Color(0xFF374151)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          secondarySelectedColor: const Color(0xFFB8A1E3),
          secondaryLabelStyle: const TextStyle(color: Colors.white),
          brightness: Brightness.light,
        ),
      );
}