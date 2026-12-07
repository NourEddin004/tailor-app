import 'package:material_ui/material_ui.dart';

import 'brand.dart';

/// Large text and large touch targets everywhere: the people using this are
/// in their 40s to 60s, often with reading glasses and busy hands.
abstract final class AppTheme {
  static const buttonHeight = 72.0;

  static ThemeData build() {
    final scheme = ColorScheme.fromSeed(
      seedColor: Brand.primary,
      primary: Brand.primary,
      secondary: Brand.accent,
      surface: Colors.white,
    );
    const base = TextTheme(
      headlineLarge: TextStyle(fontSize: 34, fontWeight: FontWeight.w700),
      headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
      titleLarge: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
      titleMedium: TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
      bodyLarge: TextStyle(fontSize: 21),
      bodyMedium: TextStyle(fontSize: 19),
      labelLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
    );
    final big = Size(double.infinity, buttonHeight);
    const shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(18)),
    );
    return ThemeData(
      colorScheme: scheme,
      fontFamily: 'ReadexPro',
      textTheme: base,
      scaffoldBackgroundColor: Brand.background,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      appBarTheme: const AppBarTheme(
        backgroundColor: Brand.primary,
        foregroundColor: Colors.white,
        centerTitle: true,
        toolbarHeight: 72,
        titleTextStyle: TextStyle(
          fontFamily: 'ReadexPro',
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
        iconTheme: IconThemeData(size: 32, color: Colors.white),
        actionsIconTheme: IconThemeData(size: 32, color: Colors.white),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: big,
          shape: shape,
          textStyle: base.labelLarge,
          iconSize: 30,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: big,
          shape: shape,
          textStyle: base.labelLarge,
          iconSize: 30,
          side: const BorderSide(color: Brand.primary, width: 2),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(64, 56),
          textStyle: base.titleMedium,
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 22),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
          borderSide: BorderSide(color: Color(0xFF9E9E9E), width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
          borderSide: BorderSide(color: Brand.primary, width: 3),
        ),
        hintStyle: TextStyle(fontSize: 21, color: Color(0xFF9E9E9E)),
        errorStyle: TextStyle(fontSize: 17),
        errorMaxLines: 3,
      ),
      cardTheme: const CardThemeData(
        color: Colors.white,
        elevation: 1,
        margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(18)),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        contentTextStyle: TextStyle(fontFamily: 'ReadexPro', fontSize: 20),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
