import '../../auth/tailor.dart';
import 'order.dart';

abstract interface class OrdersRepository {
  /// The tailor's orders, newest first, updating live.
  Stream<List<TailorOrder>> watchOrders(Tailor tailor);

  /// Saves the order and returns it with its new order number.
  Future<TailorOrder> create(Tailor tailor, OrderDraft draft);

  Future<void> setStatus(TailorOrder order, OrderStatus status);

  /// Puts ready orders on the riders' board with the shop's pickup details
  /// (name, phone, address, location, workshop photos).
  Future<void> requestRider(Tailor tailor, List<TailorOrder> orders);
}
