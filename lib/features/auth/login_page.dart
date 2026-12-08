import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/brand.dart';
import '../../core/config.dart';
import '../../core/jordan_phone.dart';
import '../../core/strings.dart';
import 'auth_cubit.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _phone = TextEditingController();
  final _pin = TextEditingController();
  String? _phoneError;

  void _submit() {
    final phone = JordanPhone.normalize(_phone.text);
    setState(() => _phoneError = phone == null ? S.badPhone : null);
    if (phone == null || _pin.text.length < 6) return;
    context.read<AuthCubit>().signIn(phone, _pin.text);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: BlocBuilder<AuthCubit, AuthState>(
                builder: (context, state) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(
                      Icons.content_cut,
                      size: 72,
                      color: Brand.primary,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      Brand.appName,
                      textAlign: TextAlign.center,
                      style: text.headlineLarge?.copyWith(color: Brand.primary),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      S.welcome,
                      textAlign: TextAlign.center,
                      style: text.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      S.loginHint,
                      textAlign: TextAlign.center,
                      style: text.bodyLarge,
                    ),
                    const SizedBox(height: 28),
                    Text(S.yourPhone, style: text.titleMedium),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(fontSize: 28, letterSpacing: 2),
                      decoration: InputDecoration(
                        hintText: S.phoneHint,
                        errorText: _phoneError,
                        prefixIcon: const Icon(Icons.phone, size: 30),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(S.pin, style: text.titleMedium),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _pin,
                      keyboardType: TextInputType.number,
                      obscureText: true,
                      maxLength: 6,
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.center,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      style: const TextStyle(fontSize: 32, letterSpacing: 12),
                      decoration: const InputDecoration(counterText: ''),
                      onSubmitted: (_) => _submit(),
                      // Sign in as soon as the 6th digit is typed: no need to
                      // find the button under the keypad.
                      onChanged: (v) {
                        if (v.length == 6) {
                          FocusScope.of(context).unfocus();
                          _submit();
                        }
                      },
                    ),
                    if (state.error) ...[
                      const SizedBox(height: 12),
                      Text(
                        S.wrongLogin,
                        textAlign: TextAlign.center,
                        style: text.bodyLarge?.copyWith(
                          color: Colors.red.shade800,
                        ),
                      ),
                    ],
                    const SizedBox(height: 28),
                    FilledButton.icon(
                      onPressed: state.busy ? null : _submit,
                      icon: state.busy
                          ? const SizedBox.square(
                              dimension: 28,
                              child: CircularProgressIndicator(),
                            )
                          : const Icon(Icons.login),
                      label: Text(state.busy ? S.sending : S.login),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      S.needHelp,
                      textAlign: TextAlign.center,
                      style: text.bodyMedium,
                    ),
                    if (AppConfig.useFakeData) ...[
                      const SizedBox(height: 12),
                      Text(
                        S.demoHint,
                        textAlign: TextAlign.center,
                        style: text.bodyMedium?.copyWith(color: Brand.accent),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
