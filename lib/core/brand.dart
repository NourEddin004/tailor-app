import 'package:material_ui/material_ui.dart';

/// Everything about the brand lives here. The name is not final yet:
/// change [appName] and the whole app (and the WhatsApp message) follows.
abstract final class Brand {
  static const appName = 'غُرزة';
  static const appNameLatin = 'Ghurza';

  static const primary = Color(0xFF1F4E5F); // deep teal, calm and readable
  static const primaryDark = Color(0xFF143642);
  static const accent = Color(0xFFE09F3E); // warm thread gold
  static const background = Color(0xFFF7F4EF);
  static const success = Color(0xFF2E7D32);
  static const whatsapp = Color(0xFF128C7E);
}
