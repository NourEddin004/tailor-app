import 'dart:async';
import 'dart:typed_data';

import '../../../core/order_code.dart';
import '../../auth/tailor.dart';
import 'order.dart';
import 'orders_repository.dart';
import 'photo_uploader.dart';

/// Sample data kept in memory, for trying the app without Firebase.
/// A pretend rider picks up requested orders after a few seconds.
class FakeOrdersRepository implements OrdersRepository {
  FakeOrdersRepository(this._photos, {this.riderDelay = const Duration(seconds: 8)});

  final PhotoUploader _photos;
  final Duration riderDelay;
  final _controller = StreamController<List<TailorOrder>>.broadcast();
  List<TailorOrder>? _orders;

  List<TailorOrder> _seed(Tailor t) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    TailorOrder o(String code, String name, String phone, String notes,
            OrderStatus s, int hoursAgo, {int? dueIn, String? price}) =>
        TailorOrder(
          code: code,
          tailorId: t.id,
          shopName: t.shopName,
          customerName: name,
          customerPhone: phone,
          photoUrl: null,
          notes: notes,
          status: s,
          createdAt: now.subtract(Duration(hours: hoursAgo)),
          dueDate: dueIn == null ? null : today.add(Duration(days: dueIn)),
          price: price,
        );
    return [
      o('482915', 'أبو أحمد', '0791234567', 'تقصير بنطلون ٣ سم', OrderStatus.received, 1, dueIn: 1, price: '2'),
      o('730264', 'أم خالد', '0782345678', 'تضييق فستان من الخصر', OrderStatus.working, 20, dueIn: 0, price: '5'),
      o('551208', 'سامي النابلسي', '0795556677', 'تركيب أزرار جاكيت', OrderStatus.working, 70, dueIn: -1, price: '1.5'),
      o('915803', 'محمد العلي', '0773456789', 'تبديل سحّاب جاكيت', OrderStatus.ready, 48, price: '3'),
      o('604117', 'رنا حدّاد', '0786667788', 'تقصير أكمام قميصين', OrderStatus.ready, 30, price: '4'),
      o('320946', 'أبو يزن', '0779998877', 'تفصيل دشداشة', OrderStatus.delivered, 120, price: '25'),
    ];
  }

  @override
  Stream<List<TailorOrder>> watchOrders(Tailor tailor) async* {
    _orders ??= _seed(tailor);
    yield List.unmodifiable(_orders!);
    yield* _controller.stream;
  }

  void _emit() => _controller.add(List.unmodifiable(_orders!));

  void _set(String code, OrderStatus status) {
    _orders = [
      for (final o in _orders ?? <TailorOrder>[]) o.code == code ? o.copyWith(status: status) : o,
    ];
    _emit();
  }

  @override
  Future<TailorOrder> create(Tailor tailor, OrderDraft draft) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    final photoUrl = draft.photoBytes == null
        ? null
        : await _photos.upload(Uint8List.fromList(draft.photoBytes!));
    final order = TailorOrder(
      code: OrderCode.generate(),
      tailorId: tailor.id,
      shopName: tailor.shopName,
      customerName: draft.customerName,
      customerPhone: draft.customerPhone,
      photoUrl: photoUrl,
      notes: draft.notes,
      status: OrderStatus.received,
      createdAt: DateTime.now(),
      dueDate: draft.dueDate,
      price: draft.price,
    );
    _orders = [order, ...?_orders];
    _emit();
    return order;
  }

  @override
  Future<void> setStatus(TailorOrder order, OrderStatus status) async => _set(order.code, status);

  @override
  Future<void> requestRider(Tailor tailor, List<TailorOrder> orders) async {
    for (final o in orders) {
      _set(o.code, OrderStatus.awaitingRider);
      Timer(riderDelay, () {
        final now = _orders?.where((x) => x.code == o.code).firstOrNull;
        if (now?.status == OrderStatus.awaitingRider) _set(o.code, OrderStatus.withRider);
      });
    }
  }
}
