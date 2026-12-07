import 'package:url_launcher/url_launcher.dart';

import '../core/jordan_phone.dart';

/// Opens WhatsApp with a ready message to the customer.
Future<bool> openWhatsapp(String localPhone, String message) => launchUrl(
  Uri.parse(
    'https://wa.me/${JordanPhone.international(localPhone)}'
    '?text=${Uri.encodeComponent(message)}',
  ),
  mode: LaunchMode.externalApplication,
);

Future<bool> callPhone(String localPhone) =>
    launchUrl(Uri(scheme: 'tel', path: localPhone));
