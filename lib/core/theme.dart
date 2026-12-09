import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'brand.dart';

/// One calm, flat theme. Large type and 60+ px targets for tailors in their
/// 40s to 60s; borders instead of shadows; black primary buttons.
abstract final class AppTheme {
  static const font = 'Plex';
  static const buttonHeight = 64.0;

  static ThemeData build() {
    final scheme = ColorScheme.fromSeed(
      seedColor: Brand.ink,
      primary: Brand.ink,
      onPrimary: Colors.white,
      secondary: Brand.accent,
      onSecondary: Brand.onAccent,
      surface: Brand.surface,
      onSurface: Brand.ink,
      error: Brand.danger,
    );
    const text = TextTheme(
      displaySmall: TextStyle(fontSize: 34, fontWeight: FontWeight.w700, height: 1.2, color: Brand.ink),
      headlineMedium: TextStyle(fontSize: 27, fontWeight: FontWeight.w700, height: 1.3, color: Brand.ink),
      titleLarge: TextStyle(fontSize: 21, fontWeight: FontWeight.w600, color: Brand.ink),
      titleMedium: TextStyle(fontSize: 19, fontWeight: FontWeight.w600, color: Brand.ink),
      bodyLarge: TextStyle(fontSize: 19, height: 1.45, color: Brand.ink),
      bodyMedium: TextStyle(fontSize: 17, height: 1.45, color: Brand.ink),
      labelLarge: TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
      labelMedium: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Brand.muted),
    );
    const shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(Brand.radius)),
    );
    const big = Size(double.infinity, buttonHeight);
    OutlineInputBorder border(Color c, [double w = 1.5]) => OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(Brand.radius)),
          borderSide: BorderSide(color: c, width: w),
        );
    return ThemeData(
      colorScheme: scheme,
      fontFamily: font,
      textTheme: text,
      scaffoldBackgroundColor: Brand.background,
      splashFactory: InkRipple.splashFactory,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      dividerTheme: const DividerThemeData(color: Brand.line, thickness: 1, space: 1),
      appBarTheme: const AppBarTheme(
        backgroundColor: Brand.background,
        foregroundColor: Brand.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        toolbarHeight: 64,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        titleTextStyle: TextStyle(fontFamily: font, fontSize: 21, fontWeight: FontWeight.w600, color: Brand.ink),
        iconTheme: IconThemeData(size: 28, color: Brand.ink),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: big,
          shape: shape,
          backgroundColor: Brand.ink,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Brand.subtle,
          disabledForegroundColor: Brand.faint,
          textStyle: text.labelLarge,
          iconSize: 26,
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: big,
          shape: shape,
          foregroundColor: Brand.ink,
          backgroundColor: Brand.surface,
          side: const BorderSide(color: Brand.line, width: 1.5),
          textStyle: text.labelLarge,
          iconSize: 26,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(56, 52),
          foregroundColor: Brand.ink,
          textStyle: text.titleMedium,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Brand.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
        border: border(Brand.line),
        enabledBorder: border(Brand.line),
        focusedBorder: border(Brand.ink, 2),
        errorBorder: border(Brand.danger),
        focusedErrorBorder: border(Brand.danger, 2),
        hintStyle: const TextStyle(fontSize: 19, color: Brand.faint),
        prefixIconColor: Brand.muted,
        errorStyle: const TextStyle(fontSize: 15),
        errorMaxLines: 3,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 76,
        backgroundColor: Brand.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: Brand.accentSoft,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => TextStyle(
            fontFamily: font,
            fontSize: 15,
            fontWeight: s.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
            color: s.contains(WidgetState.selected) ? Brand.ink : Brand.muted,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            size: 28,
            color: s.contains(WidgetState.selected) ? Brand.ink : Brand.muted,
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Colors.white : Brand.faint,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Brand.ink : Brand.subtle,
        ),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: Brand.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(Brand.radiusLg))),
        titleTextStyle: TextStyle(fontFamily: font, fontSize: 21, fontWeight: FontWeight.w700, color: Brand.ink),
        contentTextStyle: TextStyle(fontFamily: font, fontSize: 18, color: Brand.muted, height: 1.45),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Brand.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(Brand.radiusLg))),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: Brand.ink),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: Brand.ink,
        contentTextStyle: TextStyle(fontFamily: font, fontSize: 17, color: Colors.white),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
