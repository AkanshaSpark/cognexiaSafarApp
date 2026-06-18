import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import 'bus_booking_draft.dart';
import 'bus_login_or_guest_screen.dart';

class BusTravellerDetailsScreen extends StatefulWidget {
  final BusBookingDraft draft;

  const BusTravellerDetailsScreen({super.key, required this.draft});

  @override
  State<BusTravellerDetailsScreen> createState() =>
      _BusTravellerDetailsScreenState();
}

class _BusTravellerDetailsScreenState extends State<BusTravellerDetailsScreen> {
  static const Color _pageBg = Color(0xFFF5F6F8);
  static const Color _cardBg = Color(0xFFFFFFFF);
  static const Color _divider = Color(0xFFE6E6E6);

  late List<BusTravellerDraft> _travellers;
  late TextEditingController _emailController;
  late TextEditingController _mobileController;
  late TextEditingController _promoController;
  bool _promoEnabled = false;
  bool _promoApplied = false;
  late final BusBookingDraft _initialDraftSnapshot;

  @override
  void initState() {
    super.initState();
    _travellers = widget.draft.travellers;
    _emailController = TextEditingController(text: widget.draft.contactEmail);
    _mobileController = TextEditingController(text: widget.draft.contactMobile);
    _promoController = TextEditingController(text: widget.draft.promoCode);
    _promoEnabled = widget.draft.promoEnabled;
    _promoApplied = widget.draft.promoApplied;
    _initialDraftSnapshot = widget.draft;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _mobileController.dispose();
    _promoController.dispose();
    super.dispose();
  }

  void _updateTraveller(int index, BusTravellerDraft next) {
    setState(() {
      final updated = List<BusTravellerDraft>.from(_travellers);
      updated[index] = next;
      _travellers = updated;
    });
  }

  bool _validName(String value) => value.trim().isNotEmpty;

  bool _validAge(String value) {
    final age = int.tryParse(value.trim());
    return age != null && age >= 1 && age <= 120;
  }

  bool _validEmail(String value) {
    final v = value.trim();
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v);
  }

  bool _validMobile(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    return digits.length >= 10 && digits.length <= 12;
  }

  bool get _isFormValid {
    if (_travellers.isEmpty) return false;
    for (final t in _travellers) {
      if (!_validName(t.fullName)) return false;
      if (!_validAge(t.age)) return false;
    }
    return _validEmail(_emailController.text) &&
        _validMobile(_mobileController.text);
  }

  bool get _hasUnsavedChanges {
    if (_promoEnabled != _initialDraftSnapshot.promoEnabled) return true;
    if (_promoApplied != _initialDraftSnapshot.promoApplied) return true;
    if (_promoController.text.trim() != _initialDraftSnapshot.promoCode) {
      return true;
    }
    if (_emailController.text.trim() != _initialDraftSnapshot.contactEmail) {
      return true;
    }
    if (_mobileController.text.trim() != _initialDraftSnapshot.contactMobile) {
      return true;
    }
    if (_travellers.length != _initialDraftSnapshot.travellers.length) {
      return true;
    }
    for (int i = 0; i < _travellers.length; i++) {
      final a = _travellers[i];
      final b = _initialDraftSnapshot.travellers[i];
      if (a.title != b.title || a.fullName != b.fullName || a.age != b.age) {
        return true;
      }
    }
    return false;
  }

  Future<bool> _confirmDiscardIfNeeded() async {
    if (!_hasUnsavedChanges) return true;
    final result = await showDialog<bool>(
      context: context,
      builder:
          (_) => AlertDialog(
            title: const Text('Discard changes?'),
            content: const Text('You have unsaved traveller details.'),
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

  void _showValidationMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Please complete valid traveller and contact details'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _proceed() {
    if (!_isFormValid) {
      _showValidationMessage();
      return;
    }
    final nextDraft = widget.draft.copyWith(
      travellers: _travellers,
      contactEmail: _emailController.text.trim(),
      contactMobile: _mobileController.text.trim(),
      promoEnabled: _promoEnabled,
      promoCode: _promoController.text.trim(),
      promoApplied: _promoApplied,
    );
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BusLoginOrGuestScreen(draft: nextDraft),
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
            'Traveller Details',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          ),
          backgroundColor: AppTheme.primaryColor,
          foregroundColor: Colors.white,
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
          children: [
            ...List.generate(_travellers.length, (index) {
              final t = _travellers[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _cardBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Seat ${busSeatLabel(t.seatId)}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () {
                            _updateTraveller(
                              index,
                              t.copyWith(title: 'Mr', fullName: '', age: ''),
                            );
                          },
                          child: const Text('RESET'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: t.title,
                            decoration: _inputDecoration('Title'),
                            items: const [
                              DropdownMenuItem(value: 'Mr', child: Text('Mr')),
                              DropdownMenuItem(value: 'Ms', child: Text('Ms')),
                              DropdownMenuItem(
                                value: 'Mrs',
                                child: Text('Mrs'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                _updateTraveller(
                                  index,
                                  t.copyWith(title: value),
                                );
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            initialValue: t.fullName,
                            onChanged:
                                (value) => _updateTraveller(
                                  index,
                                  t.copyWith(fullName: value),
                                ),
                            decoration: _inputDecoration('Full Name'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      initialValue: t.age,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      onChanged:
                          (value) =>
                              _updateTraveller(index, t.copyWith(age: value)),
                      decoration: _inputDecoration('Age'),
                    ),
                  ],
                ),
              );
            }),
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
                    'Contact Details',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: _inputDecoration('Email ID'),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _mobileController,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: _inputDecoration('Mobile Number'),
                    onChanged: (_) => setState(() {}),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _cardBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CheckboxListTile(
                    value: _promoEnabled,
                    onChanged: (value) {
                      final enabled = value ?? false;
                      setState(() {
                        _promoEnabled = enabled;
                        if (!enabled) _promoApplied = false;
                      });
                    },
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: const Text(
                      'I have a Promo Code',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                  if (_promoEnabled) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _promoController,
                            onChanged:
                                (_) => setState(() => _promoApplied = false),
                            decoration: _inputDecoration('Enter promo code'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          height: 44,
                          child: ElevatedButton(
                            onPressed: () {
                              setState(
                                () =>
                                    _promoApplied =
                                        _promoController.text.trim().isNotEmpty,
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    _promoApplied
                                        ? 'Promo applied'
                                        : 'Enter valid promo code',
                                  ),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryColor,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text('APPLY'),
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (_promoApplied)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text(
                        'Promo applied successfully',
                        style: TextStyle(fontSize: 12, color: Colors.green),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: AnimatedPadding(
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            color: _cardBg,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: SafeArea(
              top: false,
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isFormValid ? _proceed : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'PROCEED',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ),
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
