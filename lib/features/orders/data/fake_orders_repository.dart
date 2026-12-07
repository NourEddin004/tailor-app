import 'dart:async';
import 'dart:typed_data';

import '../../../core/order_code.dart';
import '../../auth/tailor.dart';
import 'order.dart';
import 'orders_repository.dart';
import 'photo_uploader.dart';

/// Sample data kept in memory, for trying the app without Firebase.
class FakeOrdersRepository implements OrdersRepository {
  FakeOrdersRepository(this._photos);

  final PhotoUploader _photos;
  final _controller = StreamController<List<TailorOrder>>.broadcast();
  List<TailorOrder>? _orders;

  List<TailorOrder> _seed(Tailor t) {
    final now = DateTime.now();
    TailorOrder o(
      String code,
      String name,
      String phone,
      String notes,
      OrderStatus s,
      int hoursAgo,
    ) => TailorOrder(
      code: code,
      tailorId: t.id,
      shopName: t.shopName,
      customerName: name,
      customerPhone: phone,
      photoUrl: null,
      notes: notes,
      status: s,
      createdAt: now.subtract(Duration(hours: hoursAgo)),
    );
    return [
      o(
        '482915',
        'أبو أحمد',
        '0791234567',
        'تقصير بنطلون ٣ سم',
        OrderStatus.received,
        1,
      ),
      o(
        '730264',
        'أم خالد',
        '0782345678',
        'تضييق فستان من الخصر',
        OrderStatus.working,
        20,
      ),
      o(
        '915803',
        'محمد العلي',
        '0773456789',
        'تبديل سحّاب جاكيت',
        OrderStatus.ready,
        48,
      ),
    ];
  }

  @override
  Stream<List<TailorOrder>> watchOrders(Tailor tailor) async* {
    _orders ??= _seed(tailor);
    yield List.unmodifiable(_orders!);
    yield* _controller.stream;
  }

  void _emit() => _controller.add(List.unmodifiable(_orders!));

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
    );
    _orders = [order, ...?_orders];
    _emit();
    return order;
  }

  @override
  Future<void> setStatus(TailorOrder order, OrderStatus status) async {
    _orders = [
      for (final o in _orders ?? <TailorOrder>[])
        o.code == order.code ? o.copyWith(status: status) : o,
    ];
    _emit();
  }
}
