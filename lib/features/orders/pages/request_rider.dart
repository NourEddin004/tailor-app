import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/strings.dart';
import '../../../widgets/ui.dart';
import '../../auth/auth_cubit.dart';
import '../../settings/workshop_location_page.dart';
import '../data/order.dart';
import '../logic/orders_cubit.dart';

/// Sends ready orders to the riders' board. The rider needs to find the shop,
/// so the location must be set first; if it isn't, take the tailor there.
Future<void> requestRiderFor(BuildContext context, List<TailorOrder> orders) async {
  if (orders.isEmpty) return;
  final tailor = context.read<AuthCubit>().state.tailor!;
  if (!tailor.hasLocation) {
    final go = await confirm(context, title: S.needLocation, yes: S.setLocation, no: S.cancel);
    if (!go || !context.mounted) return;
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const WorkshopLocationPage()));
    return;
  }
  final cubit = context.read<OrdersCubit>();
  await cubit.requestRider(tailor, orders);
  if (context.mounted) {
    toast(context, S.ridersRequested(orders.length));
    cubit.showTab(OrdersTab.delivery);
  }
}
