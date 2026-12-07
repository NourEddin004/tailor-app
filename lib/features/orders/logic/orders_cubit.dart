import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../auth/tailor.dart';
import '../data/order.dart';
import '../data/orders_repository.dart';

class OrdersState extends Equatable {
  const OrdersState({
    this.orders = const [],
    this.loading = true,
    this.query = '',
  });

  final List<TailorOrder> orders;
  final bool loading;
  final String query;

  /// Orders still at the shop come first, delivered ones at the bottom.
  List<TailorOrder> get visible {
    final list = orders.where((o) => o.matches(query)).toList();
    list.sort((a, b) {
      final aDone = a.status == OrderStatus.delivered ? 1 : 0;
      final bDone = b.status == OrderStatus.delivered ? 1 : 0;
      if (aDone != bDone) return aDone - bDone;
      return b.createdAt.compareTo(a.createdAt);
    });
    return list;
  }

  TailorOrder? byCode(String code) =>
      orders.where((o) => o.code == code).firstOrNull;

  OrdersState copyWith({
    List<TailorOrder>? orders,
    bool? loading,
    String? query,
  }) => OrdersState(
    orders: orders ?? this.orders,
    loading: loading ?? this.loading,
    query: query ?? this.query,
  );

  @override
  List<Object?> get props => [orders, loading, query];
}

class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit(this._repo, this._tailor) : super(const OrdersState()) {
    _sub = _repo
        .watchOrders(_tailor)
        .listen(
          (orders) => emit(state.copyWith(orders: orders, loading: false)),
          onError: (_) => emit(state.copyWith(loading: false)),
        );
  }

  final OrdersRepository _repo;
  final Tailor _tailor;
  late final StreamSubscription<List<TailorOrder>> _sub;

  void search(String query) => emit(state.copyWith(query: query));

  Future<void> setStatus(TailorOrder order, OrderStatus status) async {
    // Show the change at once; the live stream confirms it.
    emit(
      state.copyWith(
        orders: [
          for (final o in state.orders)
            o.code == order.code ? o.copyWith(status: status) : o,
        ],
      ),
    );
    await _repo.setStatus(order, status);
  }

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}
