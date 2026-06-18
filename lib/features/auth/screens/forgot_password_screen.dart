import 'package:flutter/material.dart';

import '../auth/auth_scope.dart';
import '../widgets/auth_primary_button.dart';
import '../widgets/auth_text_field.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, this.prefillEmail});

  final String? prefillEmail;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _requestFormKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  String? _deliveryHint;

  @override
  void initState() {
    super.initState();
    _emailController.text = widget.prefillEmail ?? '';
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _sendResetLink() async {
    if (!_requestFormKey.currentState!.validate()) return;

    final auth = AuthScope.of(context);
    try {
      final message = await auth.requestPasswordReset(
        email: _emailController.text.trim(),
      );
      if (!mounted) return;
      setState(() => _deliveryHint = message);
      _showMessage(message);
    } catch (error) {
      if (!mounted) return;
      _showMessage(error.toString().replaceFirst('Exception: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    final size = MediaQuery.of(context).size;

    return AnimatedBuilder(
      animation: auth,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: const Color(0xFFF3F7FC),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Container(
                    padding: EdgeInsets.all(size.width < 380 ? 20 : 28),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: .05),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          style: IconButton.styleFrom(
                            backgroundColor: const Color(0xFFEAF4FF),
                          ),
                          icon: const Icon(Icons.arrow_back_rounded),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Forgot Password',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Enter your email and we will send you a password reset link.',
                          style: TextStyle(
                            color: Color(0xFF6B7A90),
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Form(
                          key: _requestFormKey,
                          child: Column(
                            children: [
                              AuthTextField(
                                controller: _emailController,
                                hintText: 'Enter Email',
                                labelText: 'Email',
                                keyboardType: TextInputType.emailAddress,
                                prefixIcon: Icons.mail_outline_rounded,
                                validator: (value) {
                                  final email = value?.trim() ?? '';
                                  if (!RegExp(
                                    r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                                  ).hasMatch(email)) {
                                    return 'Email must be valid';
                                  }
                                  return null;
                                },
                              ),
                              if (_deliveryHint != null) ...[
                                const SizedBox(height: 14),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEAF4FF),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Text(
                                    _deliveryHint!,
                                    style: const TextStyle(
                                      color: Color(0xFF21557A),
                                      fontSize: 13,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 18),
                              AuthPrimaryButton(
                                label: 'Send Reset Link',
                                onPressed: _sendResetLink,
                                isLoading: auth.isLoading,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
