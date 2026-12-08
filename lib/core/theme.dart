import 'package:material_ui/material_ui.dart';

import 'brand.dart';

/// Large text and large touch targets everywhere: the people using this are
/// in their 40s to 60s, often with reading glasses and busy hands.
abstract final class AppTheme {
  static const buttonHeight = 68.0;
  static const radius = 20.0;

  static ThemeData build() {
    final scheme = ColorScheme.fromSeed(
      seedColor: Brand.primary,
      primary: Brand.primary,
      secondary: Brand.accent,
      surface: Brand.surface,
      onSurface: Brand.ink,
    );
    const base = TextTheme(
      headlineLarge: TextStyle(
        fontSize: 34,
        fontWeight: FontWeight.w700,
        color: Brand.ink,
        height: 1.25,
      ),
      headlineMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: Brand.ink,
        height: 1.3,
      ),
      titleLarge: TextStyle(
        fontSize: 23,
        fontWeight: FontWeight.w700,
        color: Brand.ink,
      ),
      titleMedium: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: Brand.ink,
      ),
      bodyLarge: TextStyle(fontSize: 20, color: Brand.ink),
      bodyMedium: TextStyle(fontSize: 18, color: Brand.muted),
      labelLarge: TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
    );
    const big = Size(double.infinity, buttonHeight);
    const shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(radius)),
    );
    const field = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(18)),
      borderSide: BorderSide(color: Colors.transparent, width: 2),
    );
    return ThemeData(
      colorScheme: scheme,
      fontFamily: 'ReadexPro',
      textTheme: base,
      scaffoldBackgroundColor: Brand.background,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      splashFactory: InkRipple.splashFactory,
      appBarTheme: const AppBarTheme(
        backgroundColor: Brand.background,
        foregroundColor: Brand.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        toolbarHeight: 68,
        titleTextStyle: TextStyle(
          fontFamily: 'ReadexPro',
          fontSize: 21,
          fontWeight: FontWeight.w700,
          color: Brand.ink,
        ),
        iconTheme: IconThemeData(size: 28, color: Brand.ink),
        actionsIconTheme: IconThemeData(size: 28, color: Brand.ink),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: big,
          shape: shape,
          elevation: 0,
          textStyle: base.labelLarge,
          iconSize: 28,
          disabledBackgroundColor: Brand.line,
          disabledForegroundColor: Brand.muted,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: big,
          shape: shape,
          backgroundColor: Brand.surface,
          foregroundColor: Brand.primary,
          textStyle: base.labelLarge,
          iconSize: 28,
          side: const BorderSide(color: Brand.line, width: 2),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(64, 56),
          foregroundColor: Brand.primary,
          textStyle: base.titleMedium,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Brand.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 22,
        ),
        border: field,
        enabledBorder: field.copyWith(
          borderSide: const BorderSide(color: Brand.line, width: 2),
        ),
        focusedBorder: field.copyWith(
          borderSide: const BorderSide(color: Brand.primaryLight, width: 2.5),
        ),
        errorBorder: field.copyWith(
          borderSide: BorderSide(color: Colors.red.shade400, width: 2),
        ),
        focusedErrorBorder: field.copyWith(
          borderSide: BorderSide(color: Colors.red.shade600, width: 2.5),
        ),
        hintStyle: const TextStyle(fontSize: 20, color: Color(0xFFA9A6B8)),
        prefixIconColor: Brand.muted,
        errorStyle: const TextStyle(fontSize: 16),
        errorMaxLines: 3,
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: Brand.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(28)),
        ),
        titleTextStyle: TextStyle(
          fontFamily: 'ReadexPro',
          fontSize: 23,
          fontWeight: FontWeight.w700,
          color: Brand.ink,
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: Brand.primary,
      ),
      snackBarTheme: const SnackBarThemeData(
        contentTextStyle: TextStyle(fontFamily: 'ReadexPro', fontSize: 19),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
