import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

import '../../../core/brand.dart';
import '../../../core/order_code.dart';
import '../../../core/strings.dart';
import '../../../widgets/order_photo.dart';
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
    final tailor = context.select((AuthCubit c) => c.state.tailor);
    return Scaffold(
      appBar: AppBar(
        title: Text(tailor?.shopName ?? Brand.appName),
        actions: [
          IconButton(
            tooltip: S.logout,
            icon: const Icon(Icons.logout),
            onPressed: () => _confirmLogout(context),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
              child: SizedBox(
                height: 96,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: Brand.accent,
                    foregroundColor: Colors.black,
                    textStyle: const TextStyle(
                      fontFamily: 'ReadexPro',
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                    ),
                    iconSize: 44,
                  ),
                  onPressed: () => openNewOrder(context),
                  icon: const Icon(Icons.add_a_photo),
                  label: const Text(S.newOrder),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: TextField(
                onChanged: context.read<OrdersCubit>().search,
                decoration: const InputDecoration(
                  hintText: S.search,
                  prefixIcon: Icon(Icons.search, size: 30),
                  contentPadding: EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
            const Expanded(child: _OrdersList()),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text(S.logoutAsk),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text(S.no),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text(S.yes),
          ),
        ],
      ),
    );
    if (yes == true && context.mounted) context.read<AuthCubit>().signOut();
  }
}

class _OrdersList extends StatelessWidget {
  const _OrdersList();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OrdersCubit, OrdersState>(
      builder: (context, state) {
        if (state.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        final orders = state.visible;
        if (orders.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Text(
                state.orders.isEmpty ? S.noOrders : S.noResults,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 24, top: 4),
          itemCount: orders.length,
          itemBuilder: (context, i) => _OrderCard(orders[i]),
        );
      },
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard(this.order);

  final TailorOrder order;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final done = order.status == OrderStatus.delivered;
    return Opacity(
      opacity: done ? 0.6 : 1,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => BlocProvider.value(
                value: context.read<OrdersCubit>(),
                child: OrderDetailsPage(code: order.code),
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                OrderPhoto(url: order.photoUrl, size: 92),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.customerName,
                        style: text.titleLarge,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${S.orderNumber}: ${OrderCode.pretty(order.code)}',
                        style: text.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        intl.DateFormat(
                          'd/M  h:mm a',
                          'ar',
                        ).format(order.createdAt),
                        style: text.bodyMedium?.copyWith(color: Colors.black54),
                      ),
                      const SizedBox(height: 6),
                      StatusChip(order.status),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  size: 36,
                  color: Colors.black38,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void openNewOrder(BuildContext context) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const NewOrderPage()));
