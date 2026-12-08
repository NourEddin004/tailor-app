import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/brand.dart';
import '../../../core/jordan_phone.dart';
import '../../../core/order_code.dart';
import '../../../core/strings.dart';
import '../../../widgets/contact.dart';
import '../../../widgets/order_photo.dart';
import '../../../widgets/soft_card.dart';
import '../../../widgets/status_chip.dart';
import '../data/order.dart';
import '../logic/orders_cubit.dart';

/// One order: photo, customer, what to do, progress, and one big button
/// pinned at the bottom for the next step.
class OrderDetailsPage extends StatelessWidget {
  const OrderDetailsPage({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final order = context.select((OrdersCubit c) => c.state.byCode(code));
    if (order == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final next = order.status.next;
    return Scaffold(
      appBar: AppBar(
        leadingWidth: 72,
        leading: Padding(
          padding: const EdgeInsetsDirectional.only(start: 12),
          child: IconButton(
            tooltip: S.back,
            style: IconButton.styleFrom(
              backgroundColor: Brand.surface,
              side: const BorderSide(color: Brand.line, width: 2),
            ),
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        title: Text(
          '# ${OrderCode.pretty(order.code)}',
          textDirection: TextDirection.ltr,
          style: const TextStyle(
            fontFamily: 'ReadexPro',
            fontSize: 24,
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
            color: Brand.primary,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          AspectRatio(
            aspectRatio: 4 / 3,
            child: OrderPhoto(url: order.photoUrl, radius: 28),
          ),
          const SizedBox(height: 16),
          SoftCard(
            child: Row(
              children: [
                const IconBubble(Icons.person_rounded, size: 56),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.customerName,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Brand.ink,
                        ),
                      ),
                      Text(
                        JordanPhone.pretty(order.customerPhone),
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(
                          fontSize: 19,
                          color: Brand.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                _RoundAction(
                  icon: Icons.call_rounded,
                  color: Brand.primary,
                  tooltip: S.call,
                  onTap: () => callPhone(order.customerPhone),
                ),
                const SizedBox(width: 8),
                _RoundAction(
                  icon: Icons.chat_rounded,
                  color: Brand.whatsapp,
                  tooltip: S.whatsapp,
                  onTap: () => openWhatsapp(
                    order.customerPhone,
                    order.status == OrderStatus.ready
                        ? S.whatsappReady(
                            order.customerName,
                            order.shopName,
                            order.code,
                          )
                        : S.whatsappNew(
                            order.customerName,
                            order.shopName,
                            order.code,
                          ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SoftCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const IconBubble(
                  Icons.edit_note_rounded,
                  color: Brand.accent,
                  size: 56,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        S.notes,
                        style: TextStyle(fontSize: 17, color: Brand.muted),
                      ),
                      Text(
                        order.notes,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                          color: Brand.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SoftCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        S.progress,
                        style: TextStyle(fontSize: 17, color: Brand.muted),
                      ),
                    ),
                    StatusChip(order.status),
                  ],
                ),
                const SizedBox(height: 12),
                for (final s in OrderStatus.values)
                  _TimelineRow(status: s, current: order.status),
              ],
            ),
          ),
          if (order.status.previous != null) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () => context.read<OrdersCubit>().setStatus(
                order,
                order.status.previous!,
              ),
              icon: const Icon(Icons.undo_rounded, size: 24),
              label: const Text(S.undo),
            ),
          ],
        ],
      ),
      bottomNavigationBar: next == null
          ? null
          : Container(
              padding: EdgeInsets.fromLTRB(
                20,
                14,
                20,
                14 + MediaQuery.paddingOf(context).bottom,
              ),
              decoration: BoxDecoration(
                color: Brand.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
                boxShadow: Brand.shadow(1.5),
              ),
              child: SizedBox(
                height: 76,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: next.color),
                  onPressed: () async {
                    await context.read<OrdersCubit>().setStatus(order, next);
                    if (next == OrderStatus.ready) {
                      await openWhatsapp(
                        order.customerPhone,
                        S.whatsappReady(
                          order.customerName,
                          order.shopName,
                          order.code,
                        ),
                      );
                    }
                  },
                  icon: Icon(next.icon, size: 32),
                  label: Text(order.status.nextAction),
                ),
              ),
            ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      style: IconButton.styleFrom(
        backgroundColor: color.withValues(alpha: 0.12),
        minimumSize: const Size(56, 56),
      ),
      icon: Icon(icon, color: color, size: 28),
    );
  }
}

/// One step of the order's life: done (filled), current (ringed) or to come (grey).
class _TimelineRow extends StatelessWidget {
  const _TimelineRow({required this.status, required this.current});

  final OrderStatus status;
  final OrderStatus current;

  @override
  Widget build(BuildContext context) {
    final done = status.index < current.index;
    final now = status == current;
    final active = done || now;
    final last = status == OrderStatus.values.last;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: active ? status.color : Brand.background,
                  shape: BoxShape.circle,
                  border: now
                      ? Border.all(
                          color: status.color.withValues(alpha: 0.3),
                          width: 5,
                        )
                      : null,
                ),
                child: Icon(
                  done ? Icons.check_rounded : status.icon,
                  size: 20,
                  color: active ? Colors.white : Brand.muted,
                ),
              ),
              if (!last)
                Expanded(
                  child: Container(
                    width: 3,
                    margin: const EdgeInsets.symmetric(vertical: 2),
                    color: done ? status.color : Brand.line,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 20),
              child: Text(
                status.label,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: now ? FontWeight.w700 : FontWeight.w400,
                  color: active ? Brand.ink : Brand.muted,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
