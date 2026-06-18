import 'package:flutter/material.dart';

import '../auth/auth_models.dart';
import '../auth/auth_scope.dart';
import '../widgets/auth_primary_button.dart';
import '../widgets/auth_text_field.dart';

class PasswordLoginScreen extends StatefulWidget {
  const PasswordLoginScreen({super.key, required this.email});

  final String email;

  @override
  State<PasswordLoginScreen> createState() => _PasswordLoginScreenState();
}

class _PasswordLoginScreenState extends State<PasswordLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _emailController.text = widget.email;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = AuthScope.of(context);

    late final AuthResponse response;
    try {
      response = await auth.loginWithPassword(
        email: widget.email.trim(),
        password: _passwordController.text,
      );
    } catch (_) {
      if (!mounted) return;
      _showMessage('Unable to login. Please try again.');
      return;
    }

    if (!mounted) return;

    if (response.isSuccess) {
      Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false);
      return;
    }

    if (response.failureType == AuthFailureType.userNotFound) {
      _showMessage('Account not found. Please register first.');
      Navigator.pushNamed(
        context,
        '/register',
        arguments: {'prefillEmail': widget.email.trim()},
      );
      return;
    }

    _showMessage(response.message ?? 'Invalid email or password');
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);

    return AnimatedBuilder(
      animation: auth,
      builder: (context, _) {
        return Scaffold(
          body: Stack(
            children: [
              /// 🔹 BACKGROUND
              Positioned.fill(
                child: Image.asset(
                  'assets/images/pg.jpg',
                  fit: BoxFit.cover,
                ),
              ),

              /// 🔹 OVERLAY
              Positioned.fill(
                child: Container(
                  color: Colors.black.withValues(alpha: .35),
                ),
              ),

              SafeArea(
                child: Column(
                  children: [
                    /// 🔹 BACK BUTTON
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.white,
                            ),
                            icon: const Icon(Icons.arrow_back),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 10),

                    const SizedBox(height: 10),

                    /// 🔥 FORM BOX
                    Expanded(
                      child: SingleChildScrollView(
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 420),
                            child: Container(
                              // ✅ TOP MARGIN FIX
                              margin:
                                  const EdgeInsets.fromLTRB(20, 150, 20, 20),
                              // ✅ PADDING REDUCED
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),

                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: .95),
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: .25),
                                    blurRadius: 24,
                                    offset: const Offset(0, 15),
                                  ),
                                ],
                              ),

                              child: Form(
                                key: _formKey,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    const Center(
                                      child: Text(
                                        'Password Login',
                                        style: TextStyle(
                                          fontSize: 26,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),

                                    const SizedBox(height: 6),

                                    const Center(
                                      child: Text(
                                        'Welcome back. Enter your password to continue.',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: Color(0xFF6B7A90),
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),

                                    const SizedBox(height: 16),

                                    /// EMAIL
                                    AuthTextField(
                                      controller: _emailController,
                                      hintText: 'Enter Email',
                                      labelText: 'Email',
                                      readOnly: true,
                                      prefixIcon: Icons.mail_outline_rounded,
                                    ),

                                    const SizedBox(height: 10),

                                    /// PASSWORD
                                    AuthTextField(
                                      controller: _passwordController,
                                      hintText: 'Enter Password',
                                      labelText: 'Password',
                                      prefixIcon: Icons.lock_outline_rounded,
                                      obscureText: _obscurePassword,
                                      validator: (value) {
                                        if (value == null ||
                                            value.trim().isEmpty) {
                                          return 'Password is required';
                                        }
                                        return null;
                                      },
                                      suffix: IconButton(
                                        onPressed: () {
                                          setState(() => _obscurePassword =
                                              !_obscurePassword);
                                        },
                                        icon: Icon(
                                          _obscurePassword
                                              ? Icons.visibility_outlined
                                              : Icons.visibility_off_outlined,
                                        ),
                                      ),
                                    ),

                                    const SizedBox(height: 6),

                                    /// FORGOT PASSWORD
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: TextButton(
                                        onPressed: () {
                                          Navigator.pushNamed(
                                            context,
                                            '/forgot-password',
                                            arguments: {
                                              'email': widget.email.trim(),
                                            },
                                          );
                                        },
                                        child: const Text('Forgot Password?'),
                                      ),
                                    ),

                                    const SizedBox(height: 10),

                                    /// LOGIN BUTTON
                                    AuthPrimaryButton(
                                      label: 'Login',
                                      onPressed: _login,
                                      isLoading: auth.isLoading,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
