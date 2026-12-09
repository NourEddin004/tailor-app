import 'package:material_ui/material_ui.dart';

import '../../../core/brand.dart';
import '../../../core/order_code.dart';
import '../../../core/strings.dart';
import '../../../widgets/contact.dart';
import '../../../widgets/order_photo.dart';
import '../../../widgets/ui.dart';
import '../data/order.dart';
import 'new_order_page.dart';

/// The order number, very large, to show or read to the customer.
class OrderDonePage extends StatelessWidget {
  const OrderDonePage({super.key, required this.order});

  final TailorOrder order;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Brand.surface,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(color: Brand.success, shape: BoxShape.circle),
                          child: const Icon(Icons.check_rounded, color: Colors.white, size: 26),
                        ),
                        const SizedBox(width: 12),
                        const Text(S.orderSaved,
                            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Brand.ink)),
                      ],
                    ),
                    const SizedBox(height: 32),
                    const Text(S.giveNumber, style: TextStyle(fontSize: 18, color: Brand.muted)),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      decoration: BoxDecoration(
                        color: Brand.ink,
                        borderRadius: BorderRadius.circular(Brand.radiusLg),
                      ),
                      child: Column(
                        children: [
                          FittedBox(
                            child: Text(
                              OrderCode.pretty(order.code),
                              textDirection: TextDirection.ltr,
                              style: const TextStyle(
                                fontSize: 64,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 8,
                                height: 1.1,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(width: 48, height: 4, decoration: BoxDecoration(color: Brand.accent, borderRadius: BorderRadius.circular(2))),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Panel(
                      child: Row(
                        children: [
                          OrderPhoto(url: order.photoUrl, size: 64, radius: 12),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(order.customerName,
                                    style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600, color: Brand.ink)),
                                Text(order.notes,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 16, color: Brand.muted)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            ActionBar(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: Brand.whatsapp),
                    onPressed: () => openWhatsapp(
                      order.customerPhone,
                      S.whatsappNew(order.customerName, order.shopName, order.code),
                    ),
                    icon: const Icon(Icons.chat_outlined),
                    label: const Text(S.sendWhatsapp),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 58)),
                          onPressed: () => Navigator.of(context).pushReplacement(
                            MaterialPageRoute<void>(builder: (_) => const NewOrderPage()),
                          ),
                          child: const FittedBox(child: Text(S.anotherOrder)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 58)),
                          onPressed: () => Navigator.of(context).pop(),
                          child: const FittedBox(child: Text(S.toOrders)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
