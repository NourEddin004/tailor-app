import 'package:material_ui/material_ui.dart';

/// Design tokens. 60% white and warm greys, 30% ink (near-black),
/// 10% one saffron accent for the few things that must catch the eye.
///
/// The brand name is not final: change [appName] and the whole app follows.
abstract final class Brand {
  static const appName = 'غُرزة';
  static const appNameLatin = 'Ghurza';
  static const supportPhone = '0790000000'; // TODO: real support number

  // 60: surfaces
  static const background = Color(0xFFF6F6F4);
  static const surface = Color(0xFFFFFFFF);
  static const subtle = Color(0xFFEFEFEC);
  static const line = Color(0xFFE4E4E0);

  // 30: ink
  static const ink = Color(0xFF111111);
  static const inkSoft = Color(0xFF3A3A3C);
  static const muted = Color(0xFF6E6E73);
  static const faint = Color(0xFFA1A1A6);

  // 10: accent
  static const accent = Color(0xFFF2B21B);
  static const accentSoft = Color(0xFFFDF3DA);
  static const onAccent = ink;

  // Meaning only, used as small dots and text, never as big fills.
  static const success = Color(0xFF1E7F4F);
  static const info = Color(0xFF2F55D4);
  static const danger = Color(0xFFD92D20);
  static const dangerSoft = Color(0xFFFDECEA);
  static const whatsapp = Color(0xFF1FA855);

  static const radius = 16.0;
  static const radiusLg = 24.0;
}
