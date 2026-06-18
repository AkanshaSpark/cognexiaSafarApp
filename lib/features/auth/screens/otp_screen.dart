import 'package:flutter/material.dart';

import '../auth/auth_models.dart';
import '../auth/auth_scope.dart';
import '../widgets/auth_primary_button.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key, required this.mobile});

  final String mobile;

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final List<TextEditingController> _controllers =
      List<TextEditingController>.generate(6, (_) => TextEditingController());

  final List<FocusNode> _focusNodes = List<FocusNode>.generate(
    6,
    (_) => FocusNode(),
  );

  int _secondsLeft = 30;

  String get _otp => _controllers.map((controller) => controller.text).join();

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  void _startTimer() {
    Future.doWhile(() async {
      await Future<void>.delayed(const Duration(seconds: 1));
      if (!mounted || _secondsLeft == 0) {
        return false;
      }
      setState(() => _secondsLeft--);
      return _secondsLeft > 0;
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _onChanged(String value, int index) {
    if (value.isNotEmpty && index < _focusNodes.length - 1) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
  }

  Future<void> _verifyOtp() async {
    if (_otp.length != 6) {
      _showMessage('Please enter a 6 digit OTP');
      return;
    }

    final auth = AuthScope.of(context);
    late final AuthResponse response;
    try {
      response = await auth.verifyOtp(mobile: widget.mobile, otp: _otp);
    } catch (_) {
      if (!mounted) return;
      _showMessage('Unable to verify OTP. Please try again.');
      return;
    }

    if (!mounted) return;

    if (response.isSuccess) {
      Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false);
      return;
    }

    if (response.failureType == AuthFailureType.userNotFound) {
      _showMessage(
        response.message ?? 'Account not found. Please register first.',
      );
      Navigator.pushNamed(
        context,
        '/register',
        arguments: {'prefillMobile': widget.mobile},
      );
      return;
    }

    _showMessage(response.message ?? 'Invalid OTP');
  }

  Future<void> _resendOtp() async {
    final auth = AuthScope.of(context);
    late final String? otpMessage;
    try {
      otpMessage = await auth.requestOtp(widget.mobile);
    } catch (_) {
      if (!mounted) return;
      _showMessage('Unable to resend OTP. Please try again.');
      return;
    }
    if (!mounted) return;
    setState(() => _secondsLeft = 30);
    _startTimer();
    _showMessage(otpMessage ?? 'OTP sent again');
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
              Container(
                color: Colors.black.withValues(alpha: .18),
              ),

              SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 390),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 18),
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: const Color(0xFFE3ECF5),
                            width: 1.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: .18),
                              blurRadius: 25,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            IconButton(
                              onPressed: () => Navigator.pop(context),
                              style: IconButton.styleFrom(
                                backgroundColor: const Color(0xFFEAF4FF),
                              ),
                              icon: const Icon(Icons.arrow_back_rounded),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'OTP Verification',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Code sent to ${widget.mobile}',
                              style: const TextStyle(
                                color: Color(0xFF6B7A90),
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 18),
                            const Center(
                              child: Text(
                                'Enter 6 Digit Code',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF4D6480),
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: List<Widget>.generate(6, (index) {
                                return Container(
                                  width: 45,
                                  height: 58,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEAF4FF),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: const Color(0xFF7FB4EA),
                                      width: 1.8,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color:
                                            Colors.black.withValues(alpha: .08),
                                        blurRadius: 6,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: TextField(
                                    controller: _controllers[index],
                                    focusNode: _focusNodes[index],
                                    keyboardType: TextInputType.number,
                                    maxLength: 1,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.black,
                                    ),
                                    onChanged: (value) =>
                                        _onChanged(value, index),
                                    decoration: const InputDecoration(
                                      counterText: '',
                                      border: InputBorder.none,
                                      contentPadding: EdgeInsets.zero,
                                    ),
                                  ),
                                );
                              }),
                            ),
                            const SizedBox(height: 22),
                            Center(
                              child: AuthPrimaryButton(
                                label: 'Verify OTP',
                                onPressed: _verifyOtp,
                                isLoading: auth.isLoading,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Center(
                              child: TextButton(
                                onPressed: _secondsLeft > 0 ? null : _resendOtp,
                                child: Text(
                                  _secondsLeft > 0
                                      ? 'Resend OTP in ${_secondsLeft}s'
                                      : 'Resend OTP',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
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
