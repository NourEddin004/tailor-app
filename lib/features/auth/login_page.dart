import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/brand.dart';
import '../../core/config.dart';
import '../../core/jordan_phone.dart';
import '../../core/strings.dart';
import '../../widgets/wordmark.dart';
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
    FocusScope.of(context).unfocus();
    context.read<AuthCubit>().signIn(phone, _pin.text);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: Brand.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: BlocBuilder<AuthCubit, AuthState>(
                builder: (context, state) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Align(alignment: AlignmentDirectional.centerStart, child: BrandMark(size: 64)),
                    const SizedBox(height: 28),
                    Text(S.loginTitle, style: text.displaySmall),
                    const SizedBox(height: 6),
                    Text(S.loginHint, style: text.bodyLarge?.copyWith(color: Brand.muted)),
                    const SizedBox(height: 32),
                    Text(S.yourPhone, style: text.titleMedium),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.start,
                      style: const TextStyle(fontSize: 24, letterSpacing: 1.5, color: Brand.ink),
                      decoration: InputDecoration(hintText: S.phoneHint, errorText: _phoneError),
                    ),
                    const SizedBox(height: 20),
                    Text(S.pin, style: text.titleMedium),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _pin,
                      keyboardType: TextInputType.number,
                      obscureText: true,
                      obscuringCharacter: '●',
                      maxLength: 6,
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.center,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      style: const TextStyle(fontSize: 26, letterSpacing: 16, color: Brand.ink),
                      decoration: const InputDecoration(counterText: '', hintText: '● ● ● ● ● ●'),
                      onSubmitted: (_) => _submit(),
                      // Sign in as soon as the 6th digit is typed: no need to
                      // find the button under the keypad.
                      onChanged: (v) {
                        if (v.length == 6) _submit();
                      },
                    ),
                    if (state.error) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Brand.dangerSoft,
                          borderRadius: BorderRadius.circular(Brand.radius),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.error_outline_rounded, color: Brand.danger),
                            SizedBox(width: 10),
                            Expanded(child: Text(S.wrongLogin, style: TextStyle(fontSize: 17, color: Brand.danger))),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 28),
                    FilledButton(
                      onPressed: state.busy ? null : _submit,
                      child: state.busy
                          ? const SizedBox.square(dimension: 26, child: CircularProgressIndicator(strokeWidth: 3))
                          : const Text(S.login),
                    ),
                    const SizedBox(height: 16),
                    Text(S.needHelp, textAlign: TextAlign.center, style: text.bodyMedium),
                    if (AppConfig.useFakeData) ...[
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Brand.accentSoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(S.demoHint, textAlign: TextAlign.center, style: text.bodyMedium?.copyWith(color: Brand.ink)),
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
