import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/brand.dart';
import 'core/theme.dart';
import 'features/auth/auth_cubit.dart';
import 'features/auth/auth_repository.dart';
import 'features/auth/login_page.dart';
import 'features/orders/data/orders_repository.dart';
import 'features/orders/logic/orders_cubit.dart';
import 'features/orders/pages/home_page.dart';

class TailorApp extends StatelessWidget {
  const TailorApp({super.key, required this.auth, required this.orders});

  final AuthRepository auth;
  final OrdersRepository orders;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: auth),
        RepositoryProvider.value(value: orders),
      ],
      child: BlocProvider(
        create: (_) => AuthCubit(auth)..start(),
        child: MaterialApp(
          title: Brand.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.build(),
          // Arabic only for now: right-to-left everywhere.
          locale: const Locale('ar', 'JO'),
          supportedLocales: const [Locale('ar', 'JO'), Locale('ar')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          // Tapping anywhere outside a text field closes the keypad.
          builder: (context, child) => GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
            child: child,
          ),
          home: const _Root(),
        ),
      ),
    );
  }
}

class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      buildWhen: (a, b) => a.status != b.status || a.tailor != b.tailor,
      builder: (context, state) => switch (state.status) {
        AuthStatus.loading => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
        AuthStatus.signedOut => const LoginPage(),
        AuthStatus.signedIn => BlocProvider(
          key: ValueKey(state.tailor!.id),
          create: (c) => OrdersCubit(c.read<OrdersRepository>(), state.tailor!),
          child: const HomePage(),
        ),
      },
    );
  }
}
