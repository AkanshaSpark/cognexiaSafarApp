import 'package:flutter/material.dart';

import '../auth/auth_models.dart';
import '../auth/auth_scope.dart';
import '../widgets/auth_primary_button.dart';
import '../widgets/auth_text_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _continue() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = AuthScope.of(context);
    final input = _controller.text.trim();

    if (!auth.isMobileInput(input) && !auth.isEmailInput(input)) {
      _showMessage('Enter a valid email or 10-digit mobile number');
      return;
    }

    late final AccountCheckResponse account;
    try {
      account = await auth.checkAccount(input: input);
    } catch (_) {
      if (!mounted) return;
      _showMessage('Unable to connect. Please try again.');
      return;
    }
    if (!mounted) return;

    if (!account.isSuccess) {
      final message =
          account.message ?? 'Account not found. Please register first.';
      _showMessage(message);
      if (account.failureType != AuthFailureType.userNotFound) {
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 250));
      if (!mounted) return;
      Navigator.pushNamed(
        context,
        '/register',
        arguments: auth.isMobileInput(input)
            ? {'prefillMobile': auth.normalizeMobile(input)}
            : {'prefillEmail': input.toLowerCase()},
      );
      return;
    }

    final identifier = auth.isMobileInput(input)
        ? auth.normalizeMobile(input)
        : input.toLowerCase();

    if (account.shouldUsePassword) {
      Navigator.pushNamed(
        context,
        '/password-login',
        arguments: {'email': identifier},
      );
      return;
    }

    try {
      final otpMessage = await auth.requestOtp(identifier);
      if (!mounted) return;
      if (otpMessage != null && otpMessage.isNotEmpty) {
        _showMessage(otpMessage);
      }
    } catch (_) {
      if (!mounted) return;
      _showMessage('Unable to send OTP. Please try again.');
      return;
    }

    Navigator.pushNamed(context, '/otp', arguments: {'mobile': identifier});
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    final size = MediaQuery.of(context).size;

    return AnimatedBuilder(
      animation: auth,
      builder: (context, _) {
        return Scaffold(
          body: Stack(
            children: [
              // 🔵 Background Image
              Container(
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage("assets/images/pg.jpg"),
                    fit: BoxFit.cover,
                  ),
                ),
              ),

              // 🔵 Dark overlay (better look)
              Container(color: Colors.black.withValues(alpha: .2)),

              // 🔵 Main Content
              SafeArea(
                child: SingleChildScrollView(
                  child: SizedBox(
                    height: MediaQuery.of(context).size.height,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Column(
                          mainAxisSize: MainAxisSize.min, // ⭐ FIX
                          children: [
                            const SizedBox(height: 40),

                            // 🔶 Login Card
                            Container(
                              margin: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 20,
                              ), // ⭐ FIX
                              padding: EdgeInsets.all(
                                size.width < 380 ? 20 : 28,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(
                                  alpha: .85,
                                ), // ⭐ FIX
                                borderRadius: BorderRadius.circular(15),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: .15),
                                    blurRadius: 10,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min, // ⭐ FIX
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Login',
                                      style: TextStyle(
                                        fontSize: 28,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      'Continue with your email or mobile number.',
                                      style: TextStyle(
                                        color: Color(0xFF6B7A90),
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                    AuthTextField(
                                      controller: _controller,
                                      hintText: 'Enter Email or Mobile Number',
                                      labelText: 'Email or Mobile',
                                      prefixIcon: Icons.person_outline_rounded,
                                      validator: (value) {
                                        if (value == null ||
                                            value.trim().isEmpty) {
                                          return 'This field is required';
                                        }
                                        return null;
                                      },
                                      textInputAction: TextInputAction.done,
                                    ),
                                    const SizedBox(height: 20),
                                    Align(
                                      alignment: Alignment.center,
                                      child: AuthPrimaryButton(
                                        label: 'Continue',
                                        onPressed: _continue,
                                        isLoading: auth.isLoading,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    Center(
                                      child: TextButton(
                                        onPressed: () {
                                          Navigator.pushNamed(
                                            context,
                                            '/register',
                                          );
                                        },
                                        child: const Text(
                                          'New user? Create Account',
                                        ),
                                      ),
                                    ),
                                    Center(
                                      child: TextButton(
                                        onPressed: () {
                                          Navigator.pushNamedAndRemoveUntil(
                                            context,
                                            '/home',
                                            (route) => false,
                                          );
                                        },
                                        child: const Text(
                                          'Continue as Guest',
                                          style: TextStyle(
                                            color: Color.fromARGB(
                                                255, 82, 100, 141),
                                            fontSize: 14,
                                            fontWeight: FontWeight.normal,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: 40),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
