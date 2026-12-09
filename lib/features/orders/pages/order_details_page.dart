import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/brand.dart';
import '../../../core/jordan_phone.dart';
import '../../../core/order_code.dart';
import '../../../core/strings.dart';
import '../../../widgets/contact.dart';
import '../../../widgets/order_photo.dart';
import '../../../widgets/ui.dart';
import '../data/order.dart';
import '../logic/orders_cubit.dart';
import 'request_rider.dart';

/// One order: photo, customer, the work, its stages, and the next action
/// pinned at the bottom.
class OrderDetailsPage extends StatelessWidget {
  const OrderDetailsPage({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final order = context.select((OrdersCubit c) => c.state.byCode(code));
    if (order == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final cubit = context.read<OrdersCubit>();
    return Scaffold(
      appBar: AppBar(
        leading: const BackSquare(),
        leadingWidth: 72,
        title: Text(
          OrderCode.pretty(order.code),
          textDirection: TextDirection.ltr,
          style: const TextStyle(fontFamily: 'Plex', fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: 1.5, color: Brand.ink),
        ),
        actions: [
          Padding(padding: const EdgeInsetsDirectional.only(end: 20), child: StatusTag(order.status, large: true)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          AspectRatio(aspectRatio: 4 / 3, child: OrderPhoto(url: order.photoUrl, radius: Brand.radius)),
          const SizedBox(height: 12),
          Section(children: [
            SettingsRow(
              icon: Icons.person_outline_rounded,
              label: order.customerName,
              value: S.ltr(JordanPhone.pretty(order.customerPhone)),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _Round(icon: Icons.call_outlined, tooltip: S.call, onTap: () => callPhone(order.customerPhone)),
                  const SizedBox(width: 8),
                  _Round(
                    icon: Icons.chat_outlined,
                    tooltip: S.whatsapp,
                    color: Brand.whatsapp,
                    onTap: () => openWhatsapp(
                      order.customerPhone,
                      order.status == OrderStatus.ready
                          ? S.whatsappReady(order.customerName, order.shopName, order.code)
                          : S.whatsappNew(order.customerName, order.shopName, order.code),
                    ),
                  ),
                ],
              ),
            ),
            SettingsRow(icon: Icons.content_cut_rounded, label: S.notes, value: order.notes, valueColor: Brand.ink),
            if (order.dueDate != null)
              SettingsRow(
                icon: Icons.event_outlined,
                label: S.dueLabel,
                value: S.date(order.dueDate!),
                valueColor: order.overdue(DateTime.now()) ? Brand.danger : null,
              ),
            if (order.price != null)
              SettingsRow(icon: Icons.payments_outlined, label: S.price, value: S.jod(order.price!), valueColor: Brand.ink),
          ]),
          const SizedBox(height: 20),
          Section(title: S.progress, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Column(children: [for (final s in _timeline) _TimelineRow(step: s, current: order.status)]),
            ),
          ]),
          if (_previous(order.status) case final prev?) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () => cubit.setStatus(order, prev),
              icon: const Icon(Icons.undo_rounded, size: 22),
              label: const Text(S.undo),
            ),
          ],
        ],
      ),
      bottomNavigationBar: _Actions(order: order),
    );
  }

  /// Steps shown to the tailor. Waiting for a rider is part of "with rider".
  static const _timeline = [
    OrderStatus.received,
    OrderStatus.working,
    OrderStatus.ready,
    OrderStatus.withRider,
    OrderStatus.delivered,
  ];

  static OrderStatus? _previous(OrderStatus s) => switch (s) {
        OrderStatus.working => OrderStatus.received,
        OrderStatus.ready => OrderStatus.working,
        _ => null,
      };
}

/// The next step, always in the same place at the bottom.
class _Actions extends StatelessWidget {
  const _Actions({required this.order});

  final TailorOrder order;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrdersCubit>();
    Widget info(IconData icon, String text) => Row(
          children: [
            Icon(icon, color: Brand.inkSoft, size: 26),
            const SizedBox(width: 12),
            Expanded(child: Text(text, style: const TextStyle(fontSize: 17, color: Brand.inkSoft))),
          ],
        );
    final Widget child = switch (order.status) {
      OrderStatus.received => FilledButton.icon(
          onPressed: () => cubit.setStatus(order, OrderStatus.working),
          icon: const Icon(Icons.content_cut_rounded),
          label: const Text(S.startWork),
        ),
      OrderStatus.working => FilledButton.icon(
          onPressed: () async {
            await cubit.setStatus(order, OrderStatus.ready);
            await openWhatsapp(order.customerPhone, S.whatsappReady(order.customerName, order.shopName, order.code));
          },
          icon: const Icon(Icons.check_rounded),
          label: const Text(S.markReady),
        ),
      OrderStatus.ready => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: Brand.accent, foregroundColor: Brand.onAccent),
              onPressed: () => requestRiderFor(context, [order]),
              icon: const Icon(Icons.delivery_dining_rounded),
              label: const Text(S.requestRider),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 56)),
              onPressed: () => cubit.setStatus(order, OrderStatus.delivered),
              child: const Text(S.handedInShop),
            ),
          ],
        ),
      OrderStatus.awaitingRider => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            info(Icons.schedule_rounded, S.waitingRiderBody),
            const SizedBox(height: 8),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Brand.danger),
              onPressed: () => cubit.setStatus(order, OrderStatus.ready),
              child: const Text(S.cancelRider),
            ),
          ],
        ),
      OrderStatus.withRider => info(Icons.delivery_dining_rounded, S.withRiderBody),
      OrderStatus.delivered => info(Icons.task_alt_rounded, S.deliveredBody),
    };
    return ActionBar(child: child);
  }
}

class _Round extends StatelessWidget {
  const _Round({required this.icon, required this.tooltip, required this.onTap, this.color = Brand.ink});

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: tooltip,
        onPressed: onTap,
        style: IconButton.styleFrom(
          minimumSize: const Size(52, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: Brand.line),
          ),
        ),
        icon: Icon(icon, color: color, size: 24),
      );
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({required this.step, required this.current});

  final OrderStatus step;
  final OrderStatus current;

  @override
  Widget build(BuildContext context) {
    // Waiting for a rider counts as reaching the rider step.
    final at = current == OrderStatus.awaitingRider ? OrderStatus.withRider : current;
    final order = OrderDetailsPage._timeline;
    final done = order.indexOf(step) < order.indexOf(at);
    final now = step == at;
    final last = step == order.last;
    final label = now && current == OrderStatus.awaitingRider ? S.waitingRider : step.label;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: done ? Brand.ink : (now ? Brand.accent : Brand.surface),
                  shape: BoxShape.circle,
                  border: Border.all(color: done || now ? Colors.transparent : Brand.line, width: 2),
                ),
                child: done
                    ? const Icon(Icons.check_rounded, size: 18, color: Colors.white)
                    : (now ? const Icon(Icons.circle, size: 10, color: Brand.ink) : null),
              ),
              if (!last)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 2),
                    color: done ? Brand.ink : Brand.line,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 2, bottom: 18),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: now ? FontWeight.w700 : FontWeight.w400,
                  color: done || now ? Brand.ink : Brand.faint,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
