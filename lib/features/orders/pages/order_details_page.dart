import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/brand.dart';
import '../../../core/jordan_phone.dart';
import '../../../core/order_code.dart';
import '../../../core/strings.dart';
import '../../../widgets/contact.dart';
import '../../../widgets/order_photo.dart';
import '../../../widgets/status_chip.dart';
import '../data/order.dart';
import '../logic/orders_cubit.dart';

/// One order: photo, customer, what to do, and one big button for the next step.
class OrderDetailsPage extends StatelessWidget {
  const OrderDetailsPage({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final order = context.select((OrdersCubit c) => c.state.byCode(code));
    if (order == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final text = Theme.of(context).textTheme;
    final next = order.status.next;
    return Scaffold(
      appBar: AppBar(
        title: Text('${S.orderNumber} ${OrderCode.pretty(order.code)}'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            OrderPhoto(url: order.photoUrl, size: null, radius: 18),
            const SizedBox(height: 20),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                Text('${S.statusNow}:', style: text.titleMedium),
                StatusChip(order.status, large: true),
              ],
            ),
            const SizedBox(height: 20),
            _Section(
              S.customer,
              '${order.customerName}\n${JordanPhone.pretty(order.customerPhone)}',
            ),
            _Section(S.notes, order.notes),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => callPhone(order.customerPhone),
                    icon: const Icon(Icons.call),
                    label: const Text(S.call),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Brand.whatsapp,
                      side: const BorderSide(color: Brand.whatsapp, width: 2),
                    ),
                    onPressed: () => openWhatsapp(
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
                    icon: const Icon(Icons.chat),
                    label: const Text(S.whatsapp),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (next != null)
              SizedBox(
                height: 88,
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
                  icon: Icon(next.icon, size: 36),
                  label: Text(order.status.nextAction),
                ),
              ),
            if (order.status.previous != null) ...[
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () => context.read<OrdersCubit>().setStatus(
                  order,
                  order.status.previous!,
                ),
                icon: const Icon(Icons.undo, size: 26),
                label: const Text(S.undo),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.body);

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: text.bodyMedium?.copyWith(color: Colors.black54),
            ),
            const SizedBox(height: 4),
            Text(body, style: text.titleLarge),
          ],
        ),
      ),
    );
  }
}
