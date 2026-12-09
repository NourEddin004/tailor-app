import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/brand.dart';
import '../../../core/order_code.dart';
import '../../../core/strings.dart';
import '../../../widgets/order_photo.dart';
import '../../../widgets/ui.dart';
import '../../auth/auth_cubit.dart';
import '../data/order.dart';
import '../logic/orders_cubit.dart';
import 'new_order_page.dart';
import 'order_details_page.dart';
import 'request_rider.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final tailor = context.select((AuthCubit c) => c.state.tailor);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<OrdersCubit, OrdersState>(
          builder: (context, state) {
            final orders = state.visible;
            final searching = state.query.trim().isNotEmpty;
            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(tailor?.shopName ?? Brand.appName,
                            style: const TextStyle(fontSize: 16, color: Brand.muted, fontWeight: FontWeight.w500)),
                        const Text(S.tabOrders,
                            style: TextStyle(fontSize: 34, fontWeight: FontWeight.w700, color: Brand.ink, height: 1.2)),
                        const SizedBox(height: 16),
                        _NewOrderButton(onTap: () => openNewOrder(context)),
                        const SizedBox(height: 12),
                        TextField(
                          onChanged: context.read<OrdersCubit>().search,
                          decoration: const InputDecoration(
                            hintText: S.search,
                            prefixIcon: Icon(Icons.search_rounded, size: 26),
                            contentPadding: EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (!searching)
                  SliverPersistentHeader(pinned: true, delegate: _TabsHeader(state)),
                if (!searching && state.tab == OrdersTab.ready && state.ready.isNotEmpty)
                  SliverToBoxAdapter(child: _ReadyBanner(count: state.ready.length)),
                if (state.loading)
                  const SliverFillRemaining(hasScrollBody: false, child: Center(child: CircularProgressIndicator()))
                else if (orders.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _Empty(text: searching ? S.noResults : _emptyText(state.tab), tab: state.tab),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    sliver: SliverList.separated(
                      itemCount: orders.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, i) => OrderCard(orders[i]),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  static String _emptyText(OrdersTab tab) => switch (tab) {
        OrdersTab.inWork => S.emptyInWork,
        OrdersTab.ready => S.emptyReady,
        OrdersTab.delivery => S.emptyDelivery,
        OrdersTab.done => S.emptyDone,
      };
}

/// The one thing the tailor does most: black, full width, saffron icon.
class _NewOrderButton extends StatelessWidget {
  const _NewOrderButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Brand.ink,
      borderRadius: BorderRadius.circular(Brand.radius),
      child: InkWell(
        borderRadius: BorderRadius.circular(Brand.radius),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(color: Brand.accent, borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.add_rounded, color: Brand.onAccent, size: 30),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Text(S.newOrder,
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white)),
              ),
              const Icon(Icons.photo_camera_outlined, color: Colors.white54, size: 26),
            ],
          ),
        ),
      ),
    );
  }
}

/// Four stages, like a delivery app's vendor board. The active one is
/// underlined in saffron; counts are always visible.
class _TabsHeader extends SliverPersistentHeaderDelegate {
  _TabsHeader(this.state);

  final OrdersState state;

  @override
  double get minExtent => 68;
  @override
  double get maxExtent => 68;

  @override
  bool shouldRebuild(_TabsHeader old) => old.state != state;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final cubit = context.read<OrdersCubit>();
    const labels = {
      OrdersTab.inWork: S.inWork,
      OrdersTab.ready: S.ready,
      OrdersTab.delivery: S.delivery,
      OrdersTab.done: S.done,
    };
    return Container(
      color: Brand.background,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Container(
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Brand.line))),
        child: Row(
          children: [
            for (final t in OrdersTab.values)
              Expanded(
                child: InkWell(
                  onTap: () => cubit.showTab(t),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              labels[t]!,
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: state.tab == t ? FontWeight.w700 : FontWeight.w500,
                                color: state.tab == t ? Brand.ink : Brand.muted,
                              ),
                            ),
                            const SizedBox(width: 6),
                            _Count(state.count(t), active: state.tab == t, highlight: t == OrdersTab.ready),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        height: 3,
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                        decoration: BoxDecoration(
                          color: state.tab == t ? Brand.accent : Colors.transparent,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count(this.n, {required this.active, required this.highlight});

  final int n;
  final bool active;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final strong = highlight && n > 0;
    return Container(
      constraints: const BoxConstraints(minWidth: 24),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: strong ? Brand.accent : (active ? Brand.ink : Brand.subtle),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '$n',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: strong ? Brand.onAccent : (active ? Colors.white : Brand.inkSoft),
        ),
      ),
    );
  }
}

class _ReadyBanner extends StatelessWidget {
  const _ReadyBanner({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
      child: Panel(
        color: Brand.accentSoft,
        borderColor: Brand.accent.withValues(alpha: 0.5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.delivery_dining_rounded, size: 30, color: Brand.ink),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(S.readyBanner(count),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Brand.ink)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size(double.infinity, 56)),
              onPressed: () => requestRiderFor(context, context.read<OrdersCubit>().state.ready),
              icon: const Icon(Icons.local_shipping_outlined),
              label: const Text(S.requestAll),
            ),
          ],
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.text, required this.tab});

  final String text;
  final OrdersTab tab;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(40, 32, 40, 64),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(color: Brand.subtle, borderRadius: BorderRadius.circular(20)),
            child: Icon(
              switch (tab) {
                OrdersTab.inWork => Icons.checkroom_rounded,
                OrdersTab.ready => Icons.check_circle_outline_rounded,
                OrdersTab.delivery => Icons.delivery_dining_rounded,
                OrdersTab.done => Icons.task_alt_rounded,
              },
              size: 36,
              color: Brand.muted,
            ),
          ),
          const SizedBox(height: 16),
          Text(text, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, color: Brand.muted, height: 1.5)),
        ],
      ),
    );
  }
}

/// One order in the list. Name first (what the tailor remembers), then the
/// number, the work, and the status and due date.
class OrderCard extends StatelessWidget {
  const OrderCard(this.order, {super.key});

  final TailorOrder order;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Panel(
      padding: const EdgeInsets.all(12),
      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => BlocProvider.value(
          value: context.read<OrdersCubit>(),
          child: OrderDetailsPage(code: order.code),
        ),
      )),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OrderPhoto(url: order.photoUrl, size: 76, radius: 12),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(order.customerName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600, color: Brand.ink)),
                    ),
                    Text(
                      OrderCode.pretty(order.code),
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Brand.inkSoft, letterSpacing: 0.5),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(order.notes,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 16, color: Brand.muted)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    StatusTag(order.status),
                    ?_due(order, now),
                    if (order.status.tab != OrdersTab.inWork || order.dueDate == null)
                      Text(S.ago(order.createdAt, now), style: const TextStyle(fontSize: 14, color: Brand.faint)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget? _due(TailorOrder o, DateTime now) {
    if (o.dueDate == null || !o.isOpen) return null;
    if (o.overdue(now)) {
      return const Pill(S.overdue, color: Brand.danger, background: Brand.dangerSoft, icon: Icons.error_outline_rounded);
    }
    final days = DateUtils.dateOnly(o.dueDate!).difference(DateUtils.dateOnly(now)).inDays;
    if (days == 0) return const Pill(S.dueToday, color: Brand.ink, background: Brand.accentSoft, icon: Icons.schedule_rounded);
    if (days == 1) return const Pill(S.dueTomorrow, icon: Icons.schedule_rounded);
    return Pill('${o.dueDate!.day}/${o.dueDate!.month}', icon: Icons.event_outlined);
  }
}

void openNewOrder(BuildContext context) => Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const NewOrderPage()),
    );
