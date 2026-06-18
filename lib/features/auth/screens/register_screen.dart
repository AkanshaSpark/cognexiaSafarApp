import 'package:flutter/material.dart';

import '../auth/auth_models.dart';
import '../auth/auth_scope.dart';
import '../widgets/auth_primary_button.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/create_account_header.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, this.prefillEmail, this.prefillMobile});

  final String? prefillEmail;
  final String? prefillMobile;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void initState() {
    super.initState();
    _emailController.text = widget.prefillEmail ?? '';
    _mobileController.text = widget.prefillMobile ?? '';
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _createAccount() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = AuthScope.of(context);
    late final AuthResponse response;
    try {
      response = await auth.register(
        username: _usernameController.text.trim(),
        mobile: _mobileController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
    } catch (_) {
      if (!mounted) return;
      _showMessage('Unable to create account. Please try again.');
      return;
    }

    if (!mounted) return;

    if (response.isSuccess) {
      _showMessage('Account created successfully');
      auth.logout();
      Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
      return;
    }

    _showMessage(response.message ?? 'Unable to create account');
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
              // 🔵 Background Image
              Container(
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage("assets/images/pg.jpg"),
                    fit: BoxFit.cover,
                  ),
                ),
              ),

              // 🔵 Dark Overlay
              Container(color: Colors.black.withValues(alpha: .25)),

              // 🔵 Main Content
              SafeArea(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Back button
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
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

                      // Box
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 380),
                          child: Container(
                            margin: const EdgeInsets.only(
                              left: 20,
                              right: 20,
                              top:
                                  140, // ✅ zyada top space — logo aur box ke beech gap
                              bottom: 8,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 21,
                              vertical: 15,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: .95),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: .2),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const CreateAccountHeader(),
                                  AuthTextField(
                                    controller: _usernameController,
                                    hintText: 'Enter Name',
                                    labelText: 'Name',
                                    prefixIcon: Icons.person_outline_rounded,
                                    validator: (value) {
                                      if (value == null ||
                                          value.trim().isEmpty) {
                                        return 'Name is required';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 4),
                                  AuthTextField(
                                    controller: _emailController,
                                    hintText: 'Enter Email ID',
                                    labelText: 'Email ID',
                                    prefixIcon: Icons.mail_outline_rounded,
                                    keyboardType: TextInputType.emailAddress,
                                    validator: (value) {
                                      final email = value?.trim() ?? '';
                                      if (email.isEmpty) {
                                        return 'Email is required';
                                      }
                                      if (!auth.isEmailInput(email)) {
                                        return 'Enter a valid email';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 4),
                                  AuthTextField(
                                    controller: _mobileController,
                                    hintText: 'Enter Mobile Number',
                                    labelText: 'Mobile Number',
                                    prefixIcon: Icons.phone_android_rounded,
                                    keyboardType: TextInputType.phone,
                                    maxLength: 10,
                                    validator: (value) {
                                      final mobile = value?.trim() ?? '';
                                      if (mobile.isEmpty) {
                                        return 'Mobile number is required';
                                      }
                                      if (!auth.isMobileInput(mobile)) {
                                        return 'Enter a 10-digit mobile number';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 4),
                                  AuthTextField(
                                    controller: _passwordController,
                                    hintText: 'Enter Password',
                                    labelText: 'Password',
                                    prefixIcon: Icons.lock_outline_rounded,
                                    obscureText: _obscurePassword,
                                    validator: (value) {
                                      final password = value ?? '';
                                      if (password.isEmpty) {
                                        return 'Password is required';
                                      }
                                      if (password.length < 6) {
                                        return 'Use at least 6 characters';
                                      }
                                      return null;
                                    },
                                    suffix: IconButton(
                                      onPressed: () => setState(() =>
                                          _obscurePassword = !_obscurePassword),
                                      icon: Icon(
                                        _obscurePassword
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  AuthTextField(
                                    controller: _confirmPasswordController,
                                    hintText: 'Confirm Password',
                                    labelText: 'Confirm Password',
                                    prefixIcon: Icons.verified_user_outlined,
                                    obscureText: _obscureConfirmPassword,
                                    validator: (value) {
                                      if (value != _passwordController.text) {
                                        return 'Passwords do not match';
                                      }
                                      return null;
                                    },
                                    suffix: IconButton(
                                      onPressed: () => setState(() =>
                                          _obscureConfirmPassword =
                                              !_obscureConfirmPassword),
                                      icon: Icon(
                                        _obscureConfirmPassword
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  AuthPrimaryButton(
                                    label: 'Create Account',
                                    onPressed: _createAccount,
                                    isLoading: auth.isLoading,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Neeche image dikhne ke liye jagah
                      const SizedBox(height: 20),
                    ],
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
