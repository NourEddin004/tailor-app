import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/brand.dart';

/// The life of a piece. The customer and rider apps use the same values.
///
/// received -> working -> ready -> awaitingRider -> withRider -> delivered
///                           \----------------------------------> delivered
///                                (customer picked it up at the shop)
enum OrderStatus {
  received('مستلَمة', Icons.inventory_2_outlined, Brand.muted),
  working('قيد الشغل', Icons.content_cut_rounded, Brand.info),
  ready('جاهزة', Icons.check_circle_outline_rounded, Brand.success),
  awaitingRider('بانتظار السائق', Icons.schedule_rounded, Color(0xFFB7791F)),
  withRider('مع السائق', Icons.delivery_dining_rounded, Brand.info),
  delivered('تم التسليم', Icons.task_alt_rounded, Brand.muted);

  const OrderStatus(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;

  /// Which tab of the orders screen shows this status.
  OrdersTab get tab => switch (this) {
        received || working => OrdersTab.inWork,
        ready => OrdersTab.ready,
        awaitingRider || withRider => OrdersTab.delivery,
        delivered => OrdersTab.done,
      };

  static OrderStatus fromName(String? name) =>
      values.firstWhere((s) => s.name == name, orElse: () => received);
}

enum OrdersTab { inWork, ready, delivery, done }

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
    this.dueDate,
    this.price,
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

  /// The day the customer was promised. Optional.
  final DateTime? dueDate;

  /// Price in Jordanian dinars, as typed ("3", "2.5"). Optional; the rider
  /// collects it on delivery.
  final String? price;

  bool get isOpen => status.index < OrderStatus.ready.index;

  /// Promised day already passed and the piece is still not ready.
  bool overdue(DateTime now) {
    final d = dueDate;
    if (d == null || !isOpen) return false;
    return DateTime(d.year, d.month, d.day).isBefore(DateTime(now.year, now.month, now.day));
  }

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
        dueDate: dueDate,
        price: price,
      );

  bool matches(String query) {
    final q = query.trim();
    if (q.isEmpty) return true;
    final digits = q.replaceAll(' ', '');
    return customerName.contains(q) || code.contains(digits) || customerPhone.contains(digits);
  }

  @override
  List<Object?> get props => [code, status, photoUrl, notes, dueDate, price];
}

/// What the tailor fills in on the new-order screens.
class OrderDraft {
  const OrderDraft({
    required this.customerName,
    required this.customerPhone,
    required this.photoBytes,
    required this.notes,
    this.dueDate,
    this.price,
  });

  final String customerName;
  final String customerPhone;
  final List<int>? photoBytes;
  final String notes;
  final DateTime? dueDate;
  final String? price;
}
