import 'dart:convert';

import 'package:material_ui/material_ui.dart';

/// Shows an order photo from a web URL or (sample mode) a data URL,
/// with a hanger icon when there is no photo.
class OrderPhoto extends StatelessWidget {
  const OrderPhoto({super.key, required this.url, this.size, this.radius = 14});

  final String? url;
  final double? size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final u = url;
    final placeholder = Container(
      width: size,
      height: size,
      color: const Color(0xFFE8E4DC),
      child: Icon(
        Icons.checkroom,
        size: (size ?? 120) * 0.5,
        color: Colors.black38,
      ),
    );
    final Widget image;
    if (u == null) {
      image = placeholder;
    } else if (u.startsWith('data:')) {
      image = Image.memory(
        base64Decode(u.substring(u.indexOf(',') + 1)),
        width: size,
        height: size,
        fit: BoxFit.cover,
      );
    } else {
      image = Image.network(
        u,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => placeholder,
      );
    }
    return ClipRRect(borderRadius: BorderRadius.circular(radius), child: image);
  }
}
