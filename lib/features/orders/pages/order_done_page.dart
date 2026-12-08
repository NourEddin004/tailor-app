import 'package:material_ui/material_ui.dart';

import '../../../core/brand.dart';
import '../../../core/order_code.dart';
import '../../../core/strings.dart';
import '../../../widgets/contact.dart';
import '../../../widgets/order_photo.dart';
import '../data/order.dart';
import 'new_order_page.dart';

/// The order number, very big on a ticket, to show or read to the customer.
class OrderDonePage extends StatelessWidget {
  const OrderDonePage({super.key, required this.order});

  final TailorOrder order;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: EdgeInsets.fromLTRB(24, top + 28, 24, 90),
              decoration: const BoxDecoration(
                gradient: Brand.headerGradient,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(36),
                ),
              ),
              child: Column(
                children: [
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: Brand.success,
                      size: 56,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    S.orderSaved,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    S.giveNumber,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 19,
                    ),
                  ),
                ],
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -64),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _Ticket(order: order),
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -40),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: Brand.whatsapp,
                      ),
                      onPressed: () => openWhatsapp(
                        order.customerPhone,
                        S.whatsappNew(
                          order.customerName,
                          order.shopName,
                          order.code,
                        ),
                      ),
                      icon: const Icon(Icons.chat_rounded),
                      label: const Text(S.sendWhatsapp),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => Navigator.of(context)
                                .pushReplacement(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const NewOrderPage(),
                                  ),
                                ),
                            icon: const Icon(Icons.add_rounded),
                            label: const Text(S.anotherOrder),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.home_rounded),
                            label: const Text(S.home),
                          ),
                        ),
                      ],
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

class _Ticket extends StatelessWidget {
  const _Ticket({required this.order});

  final TailorOrder order;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Brand.surface,
        borderRadius: BorderRadius.circular(28),
        boxShadow: Brand.shadow(2),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
            child: Column(
              children: [
                const Text(
                  S.orderNumber,
                  style: TextStyle(fontSize: 18, color: Brand.muted),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  child: Text(
                    OrderCode.pretty(order.code),
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(
                      fontSize: 64,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 6,
                      height: 1.1,
                      color: Brand.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Dashed tear line, like a receipt.
          Row(
            children: [
              const _Notch(start: true),
              Expanded(
                child: LayoutBuilder(
                  builder: (_, c) => Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(
                      (c.maxWidth / 14).floor(),
                      (_) => Container(width: 7, height: 2, color: Brand.line),
                    ),
                  ),
                ),
              ),
              const _Notch(start: false),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                OrderPhoto(url: order.photoUrl, size: 64, radius: 16),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.customerName,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                          color: Brand.ink,
                        ),
                      ),
                      Text(
                        order.notes,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 17,
                          color: Brand.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Notch extends StatelessWidget {
  const _Notch({required this.start});

  final bool start;

  @override
  Widget build(BuildContext context) {
    const r = Radius.circular(14);
    return Container(
      width: 14,
      height: 28,
      decoration: BoxDecoration(
        color: Brand.background,
        borderRadius: BorderRadiusDirectional.only(
          topEnd: start ? r : Radius.zero,
          bottomEnd: start ? r : Radius.zero,
          topStart: start ? Radius.zero : r,
          bottomStart: start ? Radius.zero : r,
        ),
      ),
    );
  }
}
