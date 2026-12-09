import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tailor_app/app.dart';
import 'package:tailor_app/core/jordan_phone.dart';
import 'package:tailor_app/core/order_code.dart';
import 'package:tailor_app/core/strings.dart';
import 'package:tailor_app/features/auth/auth_repository.dart';
import 'package:tailor_app/features/auth/tailor.dart';
import 'package:tailor_app/features/orders/data/fake_orders_repository.dart';
import 'package:tailor_app/features/orders/data/order.dart';
import 'package:tailor_app/features/orders/data/photo_uploader.dart';
import 'package:tailor_app/features/orders/logic/new_order_cubit.dart';

void main() {
  group('JordanPhone', () {
    test('accepts local, international and Arabic-digit forms', () {
      expect(JordanPhone.normalize('0791234567'), '0791234567');
      expect(JordanPhone.normalize('079 123 4567'), '0791234567');
      expect(JordanPhone.normalize('+962 79 123 4567'), '0791234567');
      expect(JordanPhone.normalize('00962781234567'), '0781234567');
      expect(JordanPhone.normalize('٠٧٧١٢٣٤٥٦٧'), '0771234567');
      expect(JordanPhone.normalize('791234567'), '0791234567');
    });

    test('rejects landlines and wrong lengths', () {
      expect(JordanPhone.normalize('065123456'), isNull);
      expect(JordanPhone.normalize('07912345'), isNull);
      expect(JordanPhone.normalize('0761234567'), isNull);
    });

    test('formats for WhatsApp and reading', () {
      expect(JordanPhone.international('0791234567'), '962791234567');
      expect(JordanPhone.pretty('0791234567'), '079 123 4567');
    });
  });

  test('order codes are 6 digits and never start with 0', () {
    for (var i = 0; i < 500; i++) {
      expect(OrderCode.generate(), matches(RegExp(r'^[1-9]\d{5}$')));
    }
    expect(OrderCode.pretty('482915'), '482 915');
  });

  test('time ago reads as natural Arabic', () {
    final now = DateTime(2026, 12, 8, 12);
    String ago(Duration d) => S.ago(now.subtract(d), now);
    expect(ago(const Duration(hours: 1)), 'قبل ساعة');
    expect(ago(const Duration(hours: 2)), 'قبل ساعتين');
    expect(ago(const Duration(hours: 5)), 'قبل 5 ساعات');
    expect(ago(const Duration(hours: 20)), 'قبل 20 ساعة');
    expect(ago(const Duration(days: 1)), 'مبارح');
    expect(ago(const Duration(days: 2)), 'قبل يومين');
  });

  test('each status lands in the right orders tab', () {
    expect(OrderStatus.received.tab, OrdersTab.inWork);
    expect(OrderStatus.working.tab, OrdersTab.inWork);
    expect(OrderStatus.ready.tab, OrdersTab.ready);
    expect(OrderStatus.awaitingRider.tab, OrdersTab.delivery);
    expect(OrderStatus.withRider.tab, OrdersTab.delivery);
    expect(OrderStatus.delivered.tab, OrdersTab.done);
    expect(OrderStatus.fromName('nonsense'), OrderStatus.received);
  });

  group('NewOrderCubit', () {
    const tailor = Tailor(id: 't1', shopName: 'خياطة', phone: '0790000000');

    blocTest<NewOrderCubit, NewOrderState>(
      'walks the four steps and saves the order with a number',
      build: () =>
          NewOrderCubit(FakeOrdersRepository(FakePhotoUploader()), tailor),
      act: (c) async {
        c
          ..setName('  أبو أحمد ')
          ..setPhone('0791234567')
          ..setPhoto(Uint8List.fromList([1, 2, 3]))
          ..photoDone()
          ..toggleQuickNote('تقصير')
          ..setExtraNotes('٣ سم');
        await c.submit();
      },
      wait: const Duration(seconds: 1),
      verify: (c) {
        final saved = c.state.saved!;
        expect(saved.customerName, 'أبو أحمد');
        expect(saved.customerPhone, '0791234567');
        expect(saved.notes, 'تقصير، ٣ سم');
        expect(saved.code, matches(RegExp(r'^\d{6}$')));
        expect(saved.photoUrl, startsWith('data:image/jpeg;base64,'));
        expect(saved.status, OrderStatus.received);
      },
    );

    test('back goes to the previous step and stops at the first', () {
      final c = NewOrderCubit(FakeOrdersRepository(FakePhotoUploader()), tailor)
        ..setName('x');
      expect(c.state.step, NewOrderStep.phone);
      expect(c.back(), isTrue);
      expect(c.state.step, NewOrderStep.name);
      expect(c.back(), isFalse);
    });
  });

  testWidgets('sign in, then type name and phone in the new order steps', (
    tester,
  ) async {
    // A typical Android phone screen.
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    await initializeDateFormatting('ar');
    SharedPreferences.setMockInitialValues({});
    final uploader = FakePhotoUploader();
    await tester.pumpWidget(
      TailorApp(
        auth: FakeAuthRepository(),
        orders: FakeOrdersRepository(uploader),
        uploader: uploader,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(S.login), findsOneWidget);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '0791234567');
    await tester.enterText(fields.at(1), '123456');
    await tester.tap(find.text(S.login));
    await tester.pumpAndSettle();

    expect(find.text('خياطة أبو محمد'), findsOneWidget);
    expect(find.text('أبو أحمد'), findsOneWidget); // sample order

    await tester.tap(find.text(S.newOrder));
    await tester.pumpAndSettle();
    expect(find.text(S.askName), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'زبون جديد');
    await tester.pump();
    await tester.tap(find.text(S.next));
    await tester.pumpAndSettle();

    expect(find.text(S.askPhone), findsOneWidget);
    await tester.enterText(find.byType(TextField), '0651234');
    await tester.tap(find.text(S.next));
    await tester.pump();
    expect(find.text(S.badPhone), findsOneWidget);

    await tester.enterText(find.byType(TextField), '0791234567');
    await tester.tap(find.text(S.next));
    await tester.pumpAndSettle();
    expect(find.text(S.askPhoto), findsOneWidget);
  });

  testWidgets('settings shows the shop and signs out after asking', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    await initializeDateFormatting('ar');
    SharedPreferences.setMockInitialValues({});
    final uploader = FakePhotoUploader();
    await tester.pumpWidget(
      TailorApp(auth: FakeAuthRepository(), orders: FakeOrdersRepository(uploader), uploader: uploader),
    );
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '0791234567');
    await tester.enterText(fields.at(1), '123456');
    await tester.pumpAndSettle();

    await tester.tap(find.text(S.tabSettings).last);
    await tester.pumpAndSettle();
    expect(find.text(S.account), findsOneWidget);
    expect(find.text('محمد الخطيب'), findsOneWidget);

    await tester.scrollUntilVisible(find.text(S.logout), 300, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text(S.logout));
    await tester.pumpAndSettle();
    expect(find.text(S.logoutAsk), findsOneWidget);
    await tester.tap(find.text(S.logout).last);
    await tester.pumpAndSettle();
    expect(find.text(S.login), findsOneWidget);
  });
}
