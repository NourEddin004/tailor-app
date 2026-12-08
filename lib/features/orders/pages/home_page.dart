import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/brand.dart';
import '../../../core/order_code.dart';
import '../../../core/strings.dart';
import '../../../widgets/order_photo.dart';
import '../../../widgets/soft_card.dart';
import '../../../widgets/status_chip.dart';
import '../../auth/auth_cubit.dart';
import '../data/order.dart';
import '../logic/orders_cubit.dart';
import 'new_order_page.dart';
import 'order_details_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: BlocBuilder<OrdersCubit, OrdersState>(
          builder: (context, state) {
            final orders = state.visible;
            return CustomScrollView(
              slivers: [
                const SliverToBoxAdapter(child: _Header()),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                    child: TextField(
                      onChanged: context.read<OrdersCubit>().search,
                      decoration: const InputDecoration(
                        hintText: S.search,
                        prefixIcon: Icon(Icons.search_rounded, size: 28),
                        contentPadding: EdgeInsets.symmetric(vertical: 18),
                      ),
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: _Filters()),
                if (state.loading)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (orders.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _Empty(
                      text: state.orders.isEmpty ? S.noOrders : S.noResults,
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
                    sliver: SliverList.separated(
                      itemCount: orders.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, i) => _OrderCard(orders[i]),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Violet header: greeting, shop name, three numbers and the big new-order card.
class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final tailor = context.select((AuthCubit c) => c.state.tailor);
    final state = context.watch<OrdersCubit>().state;
    final top = MediaQuery.paddingOf(context).top;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: EdgeInsets.fromLTRB(20, top + 16, 20, 72),
          decoration: const BoxDecoration(
            gradient: Brand.headerGradient,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.content_cut_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          S.greeting(DateTime.now()),
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 17,
                          ),
                        ),
                        Text(
                          tailor?.shopName ?? Brand.appName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: S.logout,
                    onPressed: () => _confirmLogout(context),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.16),
                      minimumSize: const Size(52, 52),
                    ),
                    icon: const Icon(
                      Icons.logout_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  _Stat(value: state.inShop, label: S.inShop),
                  const SizedBox(width: 10),
                  _Stat(
                    value: state.count(OrderStatus.ready),
                    label: S.readyCount,
                  ),
                  const SizedBox(width: 10),
                  _Stat(value: state.today, label: S.today),
                ],
              ),
            ],
          ),
        ),
        PositionedDirectional(
          start: 20,
          end: 20,
          bottom: -40,
          child: _NewOrderCard(),
        ),
      ],
    ).withBottomSpace(40);
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text(S.logoutAsk),
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(c, false),
                  child: const Text(S.no),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.pop(c, true),
                  child: const Text(S.yes),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    if (yes == true && context.mounted) context.read<AuthCubit>().signOut();
  }
}

extension on Widget {
  Widget withBottomSpace(double space) => Padding(
    padding: EdgeInsets.only(bottom: space),
    child: this,
  );
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.13),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Text(
              '$value',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w700,
                height: 1.1,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.85),
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NewOrderCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SoftCard(
      onTap: () => openNewOrder(context),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Brand.accent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.add_a_photo_rounded,
              color: Colors.white,
              size: 32,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  S.newOrder,
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w700,
                    color: Brand.ink,
                  ),
                ),
                Text(
                  S.newOrderSub,
                  style: TextStyle(fontSize: 17, color: Brand.muted),
                ),
              ],
            ),
          ),
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: Brand.accentSoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.arrow_forward_rounded,
              color: Brand.accent,
              size: 26,
            ),
          ),
        ],
      ),
    );
  }
}

/// Status pills with counts. Delivered orders are only shown under "all".
class _Filters extends StatelessWidget {
  const _Filters();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<OrdersCubit>().state;
    final cubit = context.read<OrdersCubit>();
    Widget pill(String label, int? count, OrderStatus? value, Color color) {
      final selected = state.filter == value;
      return Padding(
        padding: const EdgeInsetsDirectional.only(end: 8),
        child: Material(
          color: selected ? color : Brand.surface,
          borderRadius: BorderRadius.circular(40),
          child: InkWell(
            borderRadius: BorderRadius.circular(40),
            onTap: () => cubit.showOnly(value),
            child: Container(
              constraints: const BoxConstraints(minHeight: 50),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(40),
                border: Border.all(
                  color: selected ? color : Brand.line,
                  width: 2,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: selected ? Colors.white : Brand.ink,
                    ),
                  ),
                  if (count != null) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? Colors.white.withValues(alpha: 0.25)
                            : color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '$count',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: selected ? Colors.white : color,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: 78,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
        children: [
          pill(S.all, null, null, Brand.primary),
          for (final s in [
            OrderStatus.received,
            OrderStatus.working,
            OrderStatus.ready,
          ])
            pill(s.label, state.count(s), s, s.color),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const IconBubble(Icons.checkroom_rounded, size: 88),
          const SizedBox(height: 16),
          Text(
            text,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard(this.order);

  final TailorOrder order;

  @override
  Widget build(BuildContext context) {
    final done = order.status == OrderStatus.delivered;
    return Opacity(
      opacity: done ? 0.55 : 1,
      child: SoftCard(
        padding: const EdgeInsets.all(12),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => BlocProvider.value(
              value: context.read<OrdersCubit>(),
              child: OrderDetailsPage(code: order.code),
            ),
          ),
        ),
        child: Row(
          children: [
            OrderPhoto(url: order.photoUrl, size: 88, radius: 18),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          order.customerName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w700,
                            color: Brand.ink,
                          ),
                        ),
                      ),
                      Text(
                        S.ago(order.createdAt, DateTime.now()),
                        style: const TextStyle(
                          fontSize: 15,
                          color: Brand.muted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '# ${OrderCode.pretty(order.code)}',
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Brand.primary,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  StatusChip(order.status),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void openNewOrder(BuildContext context) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const NewOrderPage()));
