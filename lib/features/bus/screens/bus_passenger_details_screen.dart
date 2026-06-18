// lib/screens/bus_passenger_details_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import 'bus_payment_screen.dart';

class BusPassengerDetailsScreen extends StatefulWidget {
  final String busName;
  final String busType;
  final String from;
  final String to;
  final String departTime;
  final String arriveTime;
  final String duration;
  final String date;
  final String totalAmount;
  final String travellerClass;

  const BusPassengerDetailsScreen({
    super.key,
    required this.busName,
    required this.busType,
    required this.from,
    required this.to,
    required this.departTime,
    required this.arriveTime,
    required this.duration,
    required this.date,
    required this.totalAmount,
    required this.travellerClass,
  });

  @override
  State<BusPassengerDetailsScreen> createState() =>
      _BusPassengerDetailsScreenState();
}

class _BusPassengerDetailsScreenState extends State<BusPassengerDetailsScreen> {
  final _formKey = GlobalKey<FormState>();

  // Each passenger is a map of controllers
  final List<Map<String, dynamic>> _passengers = [];

  @override
  void initState() {
    super.initState();
    _addPassenger(); // Start with 1 passenger
  }

  void _addPassenger() {
    setState(() {
      _passengers.add({
        'firstName': TextEditingController(),
        'lastName': TextEditingController(),
        'age': TextEditingController(),
        'gender': 'Male',
        'type': 'Adult', // Adult / Child / Infant
      });
    });
  }

  void _removePassenger(int index) {
    if (_passengers.length == 1) {
      _showSnack('At least one passenger is required');
      return;
    }
    setState(() {
      // Dispose controllers before removing
      (_passengers[index]['firstName'] as TextEditingController).dispose();
      (_passengers[index]['lastName'] as TextEditingController).dispose();
      (_passengers[index]['age'] as TextEditingController).dispose();
      _passengers.removeAt(index);
    });
  }

  // Contact details (shared across all passengers)
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  @override
  void dispose() {
    for (final p in _passengers) {
      (p['firstName'] as TextEditingController).dispose();
      (p['lastName'] as TextEditingController).dispose();
      (p['age'] as TextEditingController).dispose();
    }
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _proceedToPayment() {
    if (_formKey.currentState!.validate()) {
      FocusScope.of(context).unfocus();
      Navigator.push(
        context,
        MaterialPageRoute(
          builder:
              (_) => BusPaymentScreen(
                totalAmount: widget.totalAmount,
                journeyDetails: '${widget.from} → ${widget.to}',
              ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FF),
      appBar: AppBar(
        title: const Text('Passenger Details'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      bottomNavigationBar: _buildBottomBar(),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(
            children: [
              // ── Bus Summary Strip ──
              _buildBusStrip(),
              const SizedBox(height: 16),

              // ── Passenger Forms ──
              ...List.generate(
                _passengers.length,
                (i) => Column(
                  children: [
                    _buildPassengerCard(i),
                    const SizedBox(height: 14),
                  ],
                ),
              ),

              // ── Add Passenger Button ──
              if (_passengers.length < 6)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: OutlinedButton.icon(
                    onPressed: _addPassenger,
                    icon: const Icon(Icons.person_add_rounded),
                    label: const Text('Add Passenger'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.primaryColor,
                      side: BorderSide(color: AppTheme.primaryColor),
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),

              const SizedBox(height: 14),

              // ── Contact Details ──
              _buildContactCard(),

              const SizedBox(height: 14),

              // ── Important Note ──
              _buildNoteCard(),

              const SizedBox(height: 14),
            ],
          ),
        ),
      ),
    );
  }

  // ── Bus Summary Strip ──
  Widget _buildBusStrip() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.directions_bus_rounded,
            color: Colors.white,
            size: 18,
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${widget.from}  →  ${widget.to}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${widget.departTime} – ${widget.arriveTime}  •  ${widget.date}',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                widget.busName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                widget.busType,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.75),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Passenger Card ──
  Widget _buildPassengerCard(int index) {
    final p = _passengers[index];
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card Header
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Passenger ${index + 1}',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(width: 10),
              // Passenger type chip
              _typeChip(index),
              const Spacer(),
              if (_passengers.length > 1)
                GestureDetector(
                  onTap: () => _removePassenger(index),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.close_rounded,
                      color: Colors.red.shade400,
                      size: 16,
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 16),

          // First + Last Name row
          Row(
            children: [
              Expanded(
                child: _inputField(
                  label: 'First Name',
                  controller: p['firstName'] as TextEditingController,
                  hint: 'As on ID',
                  icon: Icons.person_outline_rounded,
                  validator:
                      (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                  textCapitalization: TextCapitalization.words,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _inputField(
                  label: 'Last Name',
                  controller: p['lastName'] as TextEditingController,
                  hint: 'As on ID',
                  icon: Icons.person_outline_rounded,
                  validator:
                      (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                  textCapitalization: TextCapitalization.words,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Age + Gender row
          Row(
            children: [
              Expanded(
                child: _inputField(
                  label: 'Age',
                  controller: p['age'] as TextEditingController,
                  hint: 'e.g. 28',
                  icon: Icons.cake_outlined,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Required';
                    final age = int.tryParse(v);
                    if (age == null || age < 1 || age > 120) {
                      return 'Enter valid age';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: _genderDropdown(index)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _typeChip(int index) {
    final types = ['Adult', 'Child', 'Infant'];
    final current = _passengers[index]['type'] as String;
    return GestureDetector(
      onTap: () {
        final nextIndex = (types.indexOf(current) + 1) % types.length;
        setState(() => _passengers[index]['type'] = types[nextIndex]);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: _typeColor(current).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _typeColor(current).withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              current,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: _typeColor(current),
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.swap_horiz_rounded,
              size: 12,
              color: _typeColor(current),
            ),
          ],
        ),
      ),
    );
  }

  Color _typeColor(String type) {
    switch (type) {
      case 'Child':
        return Colors.orange.shade600;
      case 'Infant':
        return Colors.pink.shade400;
      default:
        return AppTheme.primaryColor;
    }
  }

  Widget _genderDropdown(int index) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'GENDER',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: Colors.blueGrey.shade600,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF8FBFF),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFD6E6F5)),
          ),
          child: DropdownButtonFormField<String>(
            initialValue: _passengers[index]['gender'] as String,
            decoration: const InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
              prefixIcon: Icon(
                Icons.wc_rounded,
                color: AppTheme.primaryColor,
                size: 20,
              ),
            ),
            items: const [
              DropdownMenuItem(value: 'Male', child: Text('Male')),
              DropdownMenuItem(value: 'Female', child: Text('Female')),
              DropdownMenuItem(value: 'Other', child: Text('Other')),
            ],
            onChanged: (val) {
              setState(() => _passengers[index]['gender'] = val ?? 'Male');
            },
          ),
        ),
      ],
    );
  }

  // ── Contact Details Card ──
  Widget _buildContactCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.contact_phone_rounded,
                color: AppTheme.primaryColor,
                size: 20,
              ),
              const SizedBox(width: 10),
              const Text(
                'Contact Details',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Booking confirmation will be sent here',
            style: TextStyle(fontSize: 12, color: Colors.blueGrey.shade500),
          ),
          const SizedBox(height: 16),
          _inputField(
            label: 'Mobile Number',
            controller: _phoneController,
            hint: '+91 98765 43210',
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Required';
              if (v.trim().length < 10) return 'Enter valid number';
              return null;
            },
          ),
          const SizedBox(height: 12),
          _inputField(
            label: 'Email Address',
            controller: _emailController,
            hint: 'you@example.com',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Required';
              if (!v.contains('@') || !v.contains('.')) {
                return 'Enter valid email';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  // ── Note Card ──
  Widget _buildNoteCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.amber.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.amber.shade200),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.info_outline_rounded,
              color: Colors.amber.shade700,
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Please ensure all names match exactly as on your government-issued photo ID. Incorrect details may result in boarding denial.',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.amber.shade800,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Sticky Bottom Bar ──
  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.totalAmount,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
              ),
              Text(
                '${_passengers.length} Passenger${_passengers.length > 1 ? 's' : ''}',
                style: TextStyle(fontSize: 11, color: Colors.blueGrey.shade500),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed: _proceedToPayment,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Proceed to Payment',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Reusable Input Field ──
  Widget _inputField({
    required String label,
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: Colors.blueGrey.shade600,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          textCapitalization: textCapitalization,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: AppTheme.primaryColor, size: 20),
            filled: true,
            fillColor: const Color(0xFFF8FBFF),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFD6E6F5)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFD6E6F5)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: AppTheme.primaryColor,
                width: 1.4,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.red.shade300),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.red.shade400, width: 1.4),
            ),
          ),
        ),
      ],
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}
