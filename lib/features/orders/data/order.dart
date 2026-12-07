import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';

/// The life of a piece at the tailor. The customer app shows the same steps.
enum OrderStatus {
  received(
    'مستلَمة',
    'بلّشت الشغل',
    Icons.inventory_2_outlined,
    Color(0xFF5C6BC0),
  ),
  working(
    'قيد الشغل',
    'خلصت، صارت جاهزة',
    Icons.content_cut,
    Color(0xFFEF6C00),
  ),
  ready(
    'جاهزة',
    'استلمها الزبون',
    Icons.check_circle_outline,
    Color(0xFF2E7D32),
  ),
  delivered('تم التسليم', '', Icons.handshake_outlined, Color(0xFF757575));

  const OrderStatus(this.label, this.nextAction, this.icon, this.color);

  /// What the tailor and the customer read.
  final String label;

  /// The words on the one big button that moves the order forward.
  final String nextAction;
  final IconData icon;
  final Color color;

  OrderStatus? get next => index + 1 < values.length ? values[index + 1] : null;
  OrderStatus? get previous => index > 0 ? values[index - 1] : null;

  static OrderStatus fromName(String? name) =>
      values.firstWhere((s) => s.name == name, orElse: () => received);
}

class TailorOrder extends Equatable {
  const TailorOrder({
    required this.code,
    required this.tailorId,
    required this.shopName,
    required this.customerName,
    required this.customerPhone,
    required this.photoUrl,
    required this.notes,
    required this.status,
    required this.createdAt,
  });

  /// 6-digit order number, also the document id.
  final String code;
  final String tailorId;
  final String shopName;
  final String customerName;

  /// Local Jordanian form: 07XXXXXXXX.
  final String customerPhone;
  final String? photoUrl;
  final String notes;
  final OrderStatus status;
  final DateTime createdAt;

  TailorOrder copyWith({OrderStatus? status}) => TailorOrder(
    code: code,
    tailorId: tailorId,
    shopName: shopName,
    customerName: customerName,
    customerPhone: customerPhone,
    photoUrl: photoUrl,
    notes: notes,
    status: status ?? this.status,
    createdAt: createdAt,
  );

  bool matches(String query) {
    final q = query.trim();
    if (q.isEmpty) return true;
    final digits = q.replaceAll(' ', '');
    return customerName.contains(q) ||
        code.contains(digits) ||
        customerPhone.contains(digits);
  }

  @override
  List<Object?> get props => [code, status, photoUrl, notes];
}

/// What the tailor fills in on the new-order screens.
class OrderDraft {
  const OrderDraft({
    required this.customerName,
    required this.customerPhone,
    required this.photoBytes,
    required this.notes,
  });

  final String customerName;
  final String customerPhone;
  final List<int>? photoBytes;
  final String notes;
}
