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
    final top = MediaQuery.paddingOf(context).top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: SingleChildScrollView(
          child: BlocBuilder<AuthCubit, AuthState>(
            builder: (context, state) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: EdgeInsets.fromLTRB(24, top + 40, 24, 70),
                  decoration: const BoxDecoration(
                    gradient: Brand.headerGradient,
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(40),
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 92,
                        height: 92,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.18),
                              blurRadius: 24,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.content_cut_rounded,
                          size: 48,
                          color: Brand.primary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        Brand.appName,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 40,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        S.loginHint,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 19,
                        ),
                      ),
                    ],
                  ),
                ),
                Transform.translate(
                  offset: const Offset(0, -40),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 20),
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: Brand.surface,
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: Brand.shadow(2),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(S.welcome, style: text.headlineMedium),
                            const SizedBox(height: 18),
                            Text(S.yourPhone, style: text.titleMedium),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _phone,
                              keyboardType: TextInputType.phone,
                              textDirection: TextDirection.ltr,
                              style: const TextStyle(
                                fontSize: 26,
                                letterSpacing: 2,
                                color: Brand.ink,
                              ),
                              decoration: InputDecoration(
                                hintText: S.phoneHint,
                                errorText: _phoneError,
                                prefixIcon: const Icon(
                                  Icons.phone_rounded,
                                  size: 28,
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            Text(S.pin, style: text.titleMedium),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _pin,
                              keyboardType: TextInputType.number,
                              obscureText: true,
                              maxLength: 6,
                              textDirection: TextDirection.ltr,
                              textAlign: TextAlign.center,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              style: const TextStyle(
                                fontSize: 30,
                                letterSpacing: 14,
                                color: Brand.ink,
                              ),
                              decoration: const InputDecoration(
                                counterText: '',
                                prefixIcon: Icon(Icons.lock_rounded, size: 28),
                              ),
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
                              const SizedBox(height: 14),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.red.shade50,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  S.wrongLogin,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.red.shade800,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 22),
                            FilledButton.icon(
                              onPressed: state.busy ? null : _submit,
                              icon: state.busy
                                  ? const SizedBox.square(
                                      dimension: 26,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 3,
                                      ),
                                    )
                                  : const Icon(Icons.login_rounded),
                              label: Text(state.busy ? S.sending : S.login),
                            ),
                            if (AppConfig.useFakeData) ...[
                              const SizedBox(height: 12),
                              Text(
                                S.demoHint,
                                textAlign: TextAlign.center,
                                style: text.bodyMedium?.copyWith(
                                  color: Brand.accent,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    24,
                    0,
                    24,
                    24 + MediaQuery.paddingOf(context).bottom,
                  ),
                  child: Column(
                    children: [
                      Text(
                        S.needHelp,
                        textAlign: TextAlign.center,
                        style: text.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
