import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import 'bus_booking_draft.dart';
import 'bus_review_booking_screen.dart';

class BusLoginOrGuestScreen extends StatefulWidget {
  final BusBookingDraft draft;

  const BusLoginOrGuestScreen({super.key, required this.draft});

  @override
  State<BusLoginOrGuestScreen> createState() => _BusLoginOrGuestScreenState();
}

class _BusLoginOrGuestScreenState extends State<BusLoginOrGuestScreen> {
  static const Color _pageBg = Color(0xFFF5F6F8);
  static const Color _cardBg = Color(0xFFFFFFFF);
  static const Color _divider = Color(0xFFE6E6E6);

  bool _guestMode = true;
  late TextEditingController _guestEmailController;
  late TextEditingController _guestMobileController;
  String _countryCode = '+91';

  @override
  void initState() {
    super.initState();
    _guestEmailController = TextEditingController(text: widget.draft.contactEmail);
    _guestMobileController = TextEditingController(text: widget.draft.contactMobile);
    _countryCode = widget.draft.countryCode;
  }

  @override
  void dispose() {
    _guestEmailController.dispose();
    _guestMobileController.dispose();
    super.dispose();
  }

  bool _validEmail(String value) {
    final v = value.trim();
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v);
  }

  bool _validMobile(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    return digits.length >= 10 && digits.length <= 12;
  }

  bool get _guestValid =>
      _validEmail(_guestEmailController.text) &&
      _validMobile(_guestMobileController.text);

  bool get _hasUnsavedChanges {
    if (_guestEmailController.text.trim() != widget.draft.contactEmail) return true;
    if (_guestMobileController.text.trim() != widget.draft.contactMobile) return true;
    if (_countryCode != widget.draft.countryCode) return true;
    return false;
  }

  Future<bool> _confirmDiscardIfNeeded() async {
    if (!_hasUnsavedChanges) return true;
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('You have unsaved guest details.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Stay'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  void _continueGuest() {
    if (!_guestValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter valid guest email and mobile'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    final nextDraft = widget.draft.copyWith(
      contactEmail: _guestEmailController.text.trim(),
      contactMobile: _guestMobileController.text.trim(),
      countryCode: _countryCode,
      isGuestFlow: true,
    );
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BusReviewBookingScreen(draft: nextDraft),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;
        final allow = await _confirmDiscardIfNeeded();
        if (allow && mounted) Navigator.pop(context);
      },
      child: Scaffold(
        backgroundColor: _pageBg,
        appBar: AppBar(
          title: const Text(
            'Login or Continue as Guest',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          ),
          backgroundColor: AppTheme.primaryColor,
          foregroundColor: Colors.white,
        ),
        body: ListView(
          padding: EdgeInsets.fromLTRB(
            16,
            12,
            16,
            16 + MediaQuery.of(context).viewInsets.bottom,
          ),
          children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _cardBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                Icon(Icons.verified_user_outlined, size: 18),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Faster refunds, secure checkout, and saved trips',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _modeTab('Have an Account', !_guestMode, () => setState(() => _guestMode = false)),
              const SizedBox(width: 8),
              _modeTab('Continue as Guest', _guestMode, () => setState(() => _guestMode = true)),
            ],
          ),
          const SizedBox(height: 12),
          if (!_guestMode)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _cardBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Login form hook',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Account login integration will be wired with auth backend.',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton(
                      onPressed: () {},
                      child: const Text('LOGIN (HOOK)'),
                    ),
                  ),
                ],
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _cardBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Guest Details',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _guestEmailController,
                    keyboardType: TextInputType.emailAddress,
                    onChanged: (_) => setState(() {}),
                    decoration: _inputDecoration('Email'),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: _divider),
                        ),
                        child: DropdownButton<String>(
                          value: _countryCode,
                          underline: const SizedBox.shrink(),
                          items: const [
                            DropdownMenuItem(value: '+91', child: Text('+91')),
                            DropdownMenuItem(value: '+1', child: Text('+1')),
                            DropdownMenuItem(value: '+971', child: Text('+971')),
                          ],
                          onChanged: (value) {
                            if (value != null) setState(() => _countryCode = value);
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextFormField(
                          controller: _guestMobileController,
                          keyboardType: TextInputType.phone,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          onChanged: (_) => setState(() {}),
                          decoration: _inputDecoration('Mobile Number'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _guestValid ? _continueGuest : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Continue as Guest',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.g_mobiledata_rounded),
                  label: const Text('Sign in with Google'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {},
                  child: const Text('Register'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'By continuing, you agree to Terms, Privacy Policy and User Agreement.',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
            textAlign: TextAlign.center,
          ),
          ],
        ),
      ),
    );
  }

  Widget _modeTab(String label, bool active, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 42,
          decoration: BoxDecoration(
            color: active ? AppTheme.primaryColor : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: active ? AppTheme.primaryColor : _divider),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: active ? Colors.white : Colors.black87,
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _divider),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _divider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppTheme.primaryColor),
      ),
    );
  }
}
