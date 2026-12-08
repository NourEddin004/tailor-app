import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tailor_app/core/theme.dart';
import 'package:tailor_app/features/auth/auth_cubit.dart';
import 'package:tailor_app/features/auth/auth_repository.dart';
import 'package:tailor_app/features/orders/data/fake_orders_repository.dart';
import 'package:tailor_app/features/orders/data/orders_repository.dart';
import 'package:tailor_app/features/orders/data/photo_uploader.dart';
import 'package:tailor_app/features/orders/logic/new_order_cubit.dart';
import 'package:tailor_app/features/orders/pages/new_order_page.dart';

void main() {
  testWidgets('tapping a quick note selects it', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    final auth = AuthCubit(FakeAuthRepository());
    await tester.runAsync(() => auth.signIn('0791234567', '123456'));
    await tester.pumpWidget(
      RepositoryProvider<OrdersRepository>.value(
        value: FakeOrdersRepository(FakePhotoUploader()),
        child: BlocProvider.value(
          value: auth,
          child: MaterialApp(
            theme: AppTheme.build(),
            builder: (context, child) => GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
              child: child,
            ),
            home: const NewOrderPage(),
          ),
        ),
      ),
    );
    final cubit = tester.element(find.byType(Scaffold)).read<NewOrderCubit>();
    cubit
      ..setName('x')
      ..setPhone('0791234567')
      ..setPhoto(Uint8List.fromList([1]))
      ..photoDone();
    await tester.pumpAndSettle();
    await tester.tap(find.text('تقصير'));
    await tester.pump();
    expect(cubit.state.quickNotes, contains('تقصير'));
  });
}
