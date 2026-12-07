import 'package:material_ui/material_ui.dart';

import '../../../core/brand.dart';
import '../../../core/order_code.dart';
import '../../../core/strings.dart';
import '../../../widgets/contact.dart';
import '../data/order.dart';
import 'new_order_page.dart';

/// The order number, very big, to show or read to the customer.
class OrderDonePage extends StatelessWidget {
  const OrderDonePage({super.key, required this.order});

  final TailorOrder order;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),
              const Icon(Icons.check_circle, color: Brand.success, size: 96),
              Text(
                S.orderSaved,
                textAlign: TextAlign.center,
                style: text.headlineMedium,
              ),
              const SizedBox(height: 24),
              Text(
                S.giveNumber,
                textAlign: TextAlign.center,
                style: text.titleLarge,
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Brand.accent, width: 4),
                ),
                child: Text(
                  OrderCode.pretty(order.code),
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(
                    fontSize: 64,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 6,
                    color: Brand.primaryDark,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                order.customerName,
                textAlign: TextAlign.center,
                style: text.titleMedium,
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: Brand.whatsapp),
                onPressed: () => openWhatsapp(
                  order.customerPhone,
                  S.whatsappNew(order.customerName, order.shopName, order.code),
                ),
                icon: const Icon(Icons.chat),
                label: const Text(S.sendWhatsapp),
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(builder: (_) => const NewOrderPage()),
                ),
                icon: const Icon(Icons.add_a_photo),
                label: const Text(S.anotherOrder),
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.home),
                label: const Text(S.home),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
