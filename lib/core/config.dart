/// Settings passed at build time with --dart-define.
///
/// Try the app with sample data (no Firebase needed):
///   flutter run --dart-define=USE_FAKE_DATA=true
abstract final class AppConfig {
  static const useFakeData = bool.fromEnvironment('USE_FAKE_DATA');

  /// Cloudinary unsigned upload, for order photos (free tier, no card needed).
  static const cloudinaryCloud = String.fromEnvironment('CLOUDINARY_CLOUD');
  static const cloudinaryPreset = String.fromEnvironment('CLOUDINARY_PRESET');

  /// Firestore collections, shared with the customer and rider apps.
  static const tailors = 'tailors';
  static const orders = 'orders';

  /// Public, read-one-only copy of an order's status, keyed by order number.
  /// The customer app reads it; it holds no name or phone number.
  static const tracking = 'tracking';

  /// Tailors sign in with phone + PIN. Firebase Auth needs an email, so the
  /// phone number becomes one. Accounts are created by the admin.
  static String loginEmail(String phone) => '$phone@partners.invalid';
}
