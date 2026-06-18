// ============================================================
//  hotel_booking_screen.dart
//  Guest details form + booking summary
// ============================================================

import 'package:flutter/material.dart';
import '../models/hotel_model.dart';
import 'hotel_booking_confirmation_screen.dart';

class HotelBookingScreen extends StatefulWidget {
  final HotelModel hotel;
  final RoomType roomType;
  final HotelSearchQuery query;

  const HotelBookingScreen({
    super.key,
    required this.hotel,
    required this.roomType,
    required this.query,
  });

  @override
  State<HotelBookingScreen> createState() => _HotelBookingScreenState();
}

class _HotelBookingScreenState extends State<HotelBookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _requestsController = TextEditingController();
  bool _isLoading = false;
  int _selectedPayment = 0;

  final List<Map<String, dynamic>> _paymentOptions = [
    {'label': 'Pay at Hotel', 'icon': Icons.hotel, 'desc': 'No advance payment needed'},
    {'label': 'Pay Online Now', 'icon': Icons.credit_card, 'desc': 'Instant confirmation'},
    {'label': 'UPI', 'icon': Icons.account_balance, 'desc': 'Pay via UPI'},
  ];

  double get _totalPrice =>
      widget.roomType.price * widget.query.nights * widget.query.rooms;

  double get _taxes => _totalPrice * 0.12;
  double get _grandTotal => _totalPrice + _taxes;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        title: const Text('Complete Booking', style: TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: const Color(0xFF006CE4),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Booking Summary Card
                  _BookingSummaryCard(
                    hotel: widget.hotel,
                    roomType: widget.roomType,
                    query: widget.query,
                  ),
                  const SizedBox(height: 16),

                  // Guest Details
                  _SectionCard(
                    title: 'Guest Details',
                    icon: Icons.person,
                    children: [
                      _FormField(
                        controller: _nameController,
                        label: 'Full Name',
                        icon: Icons.person_outline,
                        hint: 'As on government ID',
                        validator: (v) => v == null || v.isEmpty ? 'Name required' : null,
                      ),
                      const SizedBox(height: 14),
                      _FormField(
                        controller: _emailController,
                        label: 'Email Address',
                        icon: Icons.email_outlined,
                        hint: 'For booking confirmation',
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Email required';
                          if (!v.contains('@')) return 'Enter valid email';
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      _FormField(
                        controller: _phoneController,
                        label: 'Mobile Number',
                        icon: Icons.phone_outlined,
                        hint: '+91 XXXXX XXXXX',
                        keyboardType: TextInputType.phone,
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Phone required';
                          if (v.length < 10) return 'Enter valid number';
                          return null;
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Special Requests
                  _SectionCard(
                    title: 'Special Requests',
                    icon: Icons.note_alt_outlined,
                    children: [
                      TextField(
                        controller: _requestsController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          hintText: 'E.g. Early check-in, high floor, extra bed...',
                          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(color: Color(0xFF006CE4), width: 2),
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '* Special requests cannot be guaranteed. They are subject to availability.',
                        style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Payment Options
                  _SectionCard(
                    title: 'Payment Method',
                    icon: Icons.payment,
                    children: _paymentOptions.asMap().entries.map((entry) {
                      final i = entry.key;
                      final option = entry.value;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedPayment = i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: _selectedPayment == i
                                ? const Color(0xFF006CE4).withValues(alpha: 0.06)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _selectedPayment == i
                                  ? const Color(0xFF006CE4)
                                  : Colors.grey.shade200,
                              width: _selectedPayment == i ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Radio<int>(
                                value: i,
                                groupValue: _selectedPayment,
                                activeColor: const Color(0xFF006CE4),
                                onChanged: (v) => setState(() => _selectedPayment = v!),
                              ),
                              Icon(option['icon'] as IconData,
                                  color: const Color(0xFF006CE4), size: 22),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    option['label'],
                                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                                  ),
                                  Text(
                                    option['desc'],
                                    style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  // Price Breakdown
                  _SectionCard(
                    title: 'Price Breakdown',
                    icon: Icons.receipt_long,
                    children: [
                      _PriceRow(
                        label: '₹${widget.roomType.price.toStringAsFixed(0)} × ${widget.query.nights} nights × ${widget.query.rooms} room${widget.query.rooms > 1 ? 's' : ''}',
                        value: '₹${_totalPrice.toStringAsFixed(0)}',
                      ),
                      _PriceRow(label: 'Taxes & Fees (12%)', value: '₹${_taxes.toStringAsFixed(0)}'),
                      const Divider(),
                      _PriceRow(
                        label: 'Total Amount',
                        value: '₹${_grandTotal.toStringAsFixed(0)}',
                        bold: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Cancellation Notice
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: widget.hotel.policy.freeCancellation
                          ? Colors.green.shade50
                          : Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: widget.hotel.policy.freeCancellation
                            ? Colors.green.shade200
                            : Colors.orange.shade200,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          widget.hotel.policy.freeCancellation
                              ? Icons.check_circle
                              : Icons.info_outline,
                          color: widget.hotel.policy.freeCancellation
                              ? Colors.green.shade700
                              : Colors.orange.shade700,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            widget.hotel.policy.cancellationPolicy,
                            style: TextStyle(
                              fontSize: 13,
                              color: widget.hotel.policy.freeCancellation
                                  ? Colors.green.shade800
                                  : Colors.orange.shade800,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),

            // Confirm Button
            Container(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 14,
                bottom: MediaQuery.of(context).padding.bottom + 14,
              ),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Grand Total', style: TextStyle(fontWeight: FontWeight.w500)),
                      Text(
                        '₹${_grandTotal.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF006CE4),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _confirmBooking,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF006CE4),
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.grey.shade300,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            )
                          : const Text(
                              'Confirm & Book',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                            ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      '🔒 Secure booking · Your data is safe',
                      style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmBooking() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 2)); // Simulate API

    final booking = HotelBooking(
      bookingId: 'HTL${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}',
      hotel: widget.hotel,
      roomType: widget.roomType,
      checkIn: widget.query.checkIn,
      checkOut: widget.query.checkOut,
      adults: widget.query.adults,
      children: widget.query.children,
      rooms: widget.query.rooms,
      totalPrice: _grandTotal,
      guestName: _nameController.text,
      guestEmail: _emailController.text,
      guestPhone: _phoneController.text,
      status: BookingStatus.confirmed,
      bookedAt: DateTime.now(),
      specialRequests: _requestsController.text.isNotEmpty ? _requestsController.text : null,
    );

    setState(() => _isLoading = false);

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => HotelBookingConfirmationScreen(booking: booking),
        ),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _requestsController.dispose();
    super.dispose();
  }
}

// ---- Sub Widgets ----

class _BookingSummaryCard extends StatelessWidget {
  final HotelModel hotel;
  final RoomType roomType;
  final HotelSearchQuery query;

  const _BookingSummaryCard({
    required this.hotel,
    required this.roomType,
    required this.query,
  });

  String _formatDate(DateTime d) {
    const months = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${d.day} ${months[d.month]}, ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  hotel.images.first,
                  width: 70,
                  height: 70,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      Container(width: 70, height: 70, color: Colors.grey.shade200),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(hotel.name,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                    const SizedBox(height: 4),
                    Text(roomType.name,
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                    const SizedBox(height: 4),
                    Row(
                      children: List.generate(
                        hotel.starRating,
                        (_) => const Icon(Icons.star, color: Colors.amber, size: 13),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          Row(
            children: [
              _DateInfo(label: 'Check-in', date: _formatDate(query.checkIn), time: hotel.policy.checkIn),
              Container(width: 1, height: 40, color: Colors.grey.shade200, margin: const EdgeInsets.symmetric(horizontal: 16)),
              _DateInfo(label: 'Check-out', date: _formatDate(query.checkOut), time: hotel.policy.checkOut),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF006CE4).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${query.nights} Night${query.nights > 1 ? 's' : ''}',
                  style: const TextStyle(
                    color: Color(0xFF006CE4),
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.people, size: 15, color: Colors.grey.shade600),
              const SizedBox(width: 6),
              Text(
                '${query.adults} Adult${query.adults > 1 ? 's' : ''}${query.children > 0 ? ', ${query.children} Children' : ''} · ${query.rooms} Room${query.rooms > 1 ? 's' : ''}',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DateInfo extends StatelessWidget {
  final String label;
  final String date;
  final String time;
  const _DateInfo({required this.label, required this.date, required this.time});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
        Text(date, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
        Text(time, style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _SectionCard({required this.title, required this.icon, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFF006CE4), size: 18),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}

class _FormField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final String hint;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  const _FormField({
    required this.controller,
    required this.label,
    required this.icon,
    required this.hint,
    this.keyboardType,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 12),
        prefixIcon: Icon(icon, color: const Color(0xFF006CE4), size: 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF006CE4), width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.red),
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;

  const _PriceRow({required this.label, required this.value, this.bold = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: bold ? const Color(0xFF1A1A2E) : Colors.grey.shade600,
              fontWeight: bold ? FontWeight.w700 : FontWeight.normal,
              fontSize: bold ? 15 : 13,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: bold ? const Color(0xFF006CE4) : const Color(0xFF1A1A2E),
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              fontSize: bold ? 16 : 13,
            ),
          ),
        ],
      ),
    );
  }
}
