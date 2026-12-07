/// Jordanian mobile numbers: 07 7/8/9 + 7 digits, e.g. 0791234567.
abstract final class JordanPhone {
  static const _arabicDigits = '٠١٢٣٤٥٦٧٨٩';

  /// Turns whatever was typed (Arabic digits, spaces, +962, 00962) into
  /// the local form 07XXXXXXXX. Returns null if it is not a Jordanian mobile.
  static String? normalize(String input) {
    var s = StringBuffer();
    for (final ch in input.split('')) {
      final i = _arabicDigits.indexOf(ch);
      if (i >= 0) {
        s.write(i);
      } else if (RegExp(r'\d').hasMatch(ch)) {
        s.write(ch);
      }
    }
    var digits = s.toString();
    if (digits.startsWith('00962')) digits = '0${digits.substring(5)}';
    if (digits.startsWith('962')) digits = '0${digits.substring(3)}';
    if (digits.startsWith('7') && digits.length == 9) digits = '0$digits';
    return RegExp(r'^07[789]\d{7}$').hasMatch(digits) ? digits : null;
  }

  /// International form for WhatsApp links: 9627XXXXXXXX.
  static String international(String local) => '962${local.substring(1)}';

  /// 079 123 4567, easier to read aloud.
  static String pretty(String local) =>
      '${local.substring(0, 3)} ${local.substring(3, 6)} ${local.substring(6)}';
}
