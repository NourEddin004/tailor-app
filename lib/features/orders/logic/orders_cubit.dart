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
    this.tab = OrdersTab.inWork,
  });

  final List<TailorOrder> orders;
  final bool loading;
  final String query;
  final OrdersTab tab;

  int count(OrdersTab t) => orders.where((o) => o.status.tab == t).length;

  List<TailorOrder> get ready => orders.where((o) => o.status == OrderStatus.ready).toList();

  /// The current tab's orders. A search looks through every tab.
  /// Overdue and soonest-due first, then newest.
  List<TailorOrder> get visible {
    final searching = query.trim().isNotEmpty;
    final list = orders
        .where((o) => searching ? o.matches(query) : o.status.tab == tab)
        .toList();
    final far = DateTime(9999);
    list.sort((a, b) {
      if (tab == OrdersTab.inWork && !searching) {
        final byDue = (a.dueDate ?? far).compareTo(b.dueDate ?? far);
        if (byDue != 0) return byDue;
      }
      return b.createdAt.compareTo(a.createdAt);
    });
    return list;
  }

  TailorOrder? byCode(String code) => orders.where((o) => o.code == code).firstOrNull;

  OrdersState copyWith({List<TailorOrder>? orders, bool? loading, String? query, OrdersTab? tab}) =>
      OrdersState(
        orders: orders ?? this.orders,
        loading: loading ?? this.loading,
        query: query ?? this.query,
        tab: tab ?? this.tab,
      );

  @override
  List<Object?> get props => [orders, loading, query, tab];
}

class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit(this._repo, Tailor tailor) : super(const OrdersState()) {
    _sub = _repo.watchOrders(tailor).listen(
          (orders) => emit(state.copyWith(orders: orders, loading: false)),
          onError: (_) => emit(state.copyWith(loading: false)),
        );
  }

  final OrdersRepository _repo;
  late final StreamSubscription<List<TailorOrder>> _sub;

  void search(String query) => emit(state.copyWith(query: query));

  void showTab(OrdersTab tab) => emit(state.copyWith(tab: tab));

  void _optimistic(Iterable<String> codes, OrderStatus status) => emit(state.copyWith(orders: [
        for (final o in state.orders) codes.contains(o.code) ? o.copyWith(status: status) : o,
      ]));

  Future<void> setStatus(TailorOrder order, OrderStatus status) async {
    _optimistic([order.code], status); // the live stream confirms it
    await _repo.setStatus(order, status);
  }

  Future<void> requestRider(Tailor tailor, List<TailorOrder> orders) async {
    _optimistic(orders.map((o) => o.code), OrderStatus.awaitingRider);
    await _repo.requestRider(tailor, orders);
  }

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}
