import 'dart:math';

/// Order numbers are 6 digits, never starting with 0, so they are easy to
/// say on the phone and to type in the customer app.
abstract final class OrderCode {
  static final _random = Random.secure();

  static String generate() => (100000 + _random.nextInt(900000)).toString();

  /// "482915" -> "482 915"
  static String pretty(String code) =>
      code.length == 6 ? '${code.substring(0, 3)} ${code.substring(3)}' : code;
}
