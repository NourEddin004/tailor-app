import 'package:material_ui/material_ui.dart';

/// Everything about the brand lives here. The name is not final yet:
/// change [appName] and the whole app (and the WhatsApp message) follows.
abstract final class Brand {
  static const appName = 'غُرزة';
  static const appNameLatin = 'Ghurza';

  // Deep violet with a warm coral accent: modern, and readable for older eyes.
  static const primary = Color(0xFF4C1D95);
  static const primaryLight = Color(0xFF7C3AED);
  static const primaryDark = Color(0xFF2E1065);
  static const primarySoft = Color(0xFFF1EBFE);
  static const accent = Color(0xFFFF6B4A);
  static const accentSoft = Color(0xFFFFEDE8);

  static const background = Color(0xFFF6F5FA);
  static const surface = Colors.white;
  static const ink = Color(0xFF1A1530);
  static const muted = Color(0xFF6B6880);
  static const line = Color(0xFFE7E5EF);

  static const success = Color(0xFF16A34A);
  static const whatsapp = Color(0xFF1DAA61);

  static const headerGradient = LinearGradient(
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
    colors: [primaryLight, primary, primaryDark],
  );

  static List<BoxShadow> shadow([double strength = 1]) => [
    BoxShadow(
      color: primaryDark.withValues(alpha: 0.07 * strength),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];
}
