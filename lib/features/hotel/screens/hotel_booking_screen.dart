// ============================================================
//  hotel_booking_screen.dart
//  Guest details form + price breakdown
// ============================================================

import 'package:cognexiai_safar/features/hotel/models/hotel_model.dart';
import 'package:cognexiai_safar/features/hotel/screens/review_booking_screen.dart';
import 'package:cognexiai_safar/features/hotel/theme/hotel_app_theme.dart';
import 'package:cognexiai_safar/features/hotel/widgets/hotel_circle_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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

  int get _durationCount =>
      widget.query.hours > 0 ? widget.query.hours : widget.query.nights;

  double get _totalPrice =>
      widget.roomType.price * _durationCount * widget.query.rooms;

  double get _taxes => _totalPrice * 0.12;
  double get _grandTotal => _totalPrice + _taxes;

  String? _validateFullName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return 'Full name is required';
    if (name.length < 3 || !name.contains(' ')) {
      return 'Enter your full name';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    final emailRegex = RegExp(r'^[\w\.-]+@([\w-]+\.)+[\w-]{2,}$');
    if (email.isEmpty || !emailRegex.hasMatch(email)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  String? _validateMobileNumber(String? value) {
    final mobile = value?.trim() ?? '';
    if (!RegExp(r'^\d{10}$').hasMatch(mobile)) {
      return 'Mobile number must be exactly 10 digits';
    }
    return null;
  }

  String? _firstGuestDetailsError() {
    return _validateFullName(_nameController.text) ??
        _validateEmail(_emailController.text) ??
        _validateMobileNumber(_phoneController.text);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: AppColors.textLight),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.error,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Future<void> _confirmBooking() async {
    final fieldsAreValid = _formKey.currentState!.validate();
    final detailsError = _firstGuestDetailsError();
    if (!fieldsAreValid || detailsError != null) {
      _showError(detailsError ?? 'Please check guest details');
      return;
    }

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 250));
    if (!mounted) return;

    final booking = HotelBooking(
      bookingId:
          'HTL${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}',
      hotel: widget.hotel,
      roomType: widget.roomType,
      checkIn: widget.query.checkIn,
      checkOut: widget.query.checkOut,
      adults: widget.query.adults,
      children: widget.query.children,
      rooms: widget.query.rooms,
      totalPrice: _grandTotal,
      guestName: _nameController.text.trim(),
      guestEmail: _emailController.text.trim(),
      guestPhone: _phoneController.text.trim(),
      status: BookingStatus.pending,
      bookedAt: DateTime.now(),
      specialRequests: _requestsController.text.trim().isEmpty
          ? null
          : _requestsController.text.trim(),
    );

    setState(() => _isLoading = false);

    Navigator.push(
      context,
      _hotelFlowRoute(ReviewBookingScreen(booking: booking)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Complete Booking',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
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
                  _BookingSummaryCard(
                    hotel: widget.hotel,
                    roomType: widget.roomType,
                    query: widget.query,
                  ),
                  const SizedBox(height: 16),
                  _SectionCard(
                    title: 'Guest Details',
                    icon: Icons.person,
                    children: [
                      _FormField(
                        controller: _nameController,
                        label: 'Full Name',
                        icon: Icons.person_outline,
                        hint: 'As on government ID',
                        textInputAction: TextInputAction.next,
                        validator: _validateFullName,
                      ),
                      const SizedBox(height: 14),
                      _FormField(
                        controller: _emailController,
                        label: 'Email Address',
                        icon: Icons.email_outlined,
                        hint: 'For booking confirmation',
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        validator: _validateEmail,
                      ),
                      const SizedBox(height: 14),
                      _FormField(
                        controller: _phoneController,
                        label: 'Mobile Number',
                        icon: Icons.phone_outlined,
                        hint: '10 digit mobile number',
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.done,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(10),
                        ],
                        validator: _validateMobileNumber,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _SectionCard(
                    title: 'Special Requests',
                    icon: Icons.note_alt_outlined,
                    children: [
                      TextFormField(
                        controller: _requestsController,
                        maxLines: 3,
                        decoration: _inputDecoration(
                          hint: 'Early check-in, high floor, extra bed...',
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Special requests are subject to availability.',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _SectionCard(
                    title: 'Price Breakdown',
                    icon: Icons.receipt_long,
                    children: [
                      _PriceRow(
                        label: widget.query.hours > 0
                            ? 'Rs. ${widget.roomType.price.toStringAsFixed(0)} x ${widget.query.hours} hours x ${widget.query.rooms} room${widget.query.rooms > 1 ? 's' : ''}'
                            : 'Rs. ${widget.roomType.price.toStringAsFixed(0)} x ${widget.query.nights} nights x ${widget.query.rooms} room${widget.query.rooms > 1 ? 's' : ''}',
                        value: 'Rs. ${_totalPrice.toStringAsFixed(0)}',
                      ),
                      _PriceRow(
                        label: 'Taxes & Fees (12%)',
                        value: 'Rs. ${_taxes.toStringAsFixed(0)}',
                      ),
                      const Divider(),
                      _PriceRow(
                        label: 'Total Amount',
                        value: 'Rs. ${_grandTotal.toStringAsFixed(0)}',
                        bold: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: widget.hotel.policy.freeCancellation
                          ? AppColors.success.withValues(alpha: 0.1)
                          : AppColors.warning.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: widget.hotel.policy.freeCancellation
                            ? AppColors.success.withValues(alpha: 0.25)
                            : AppColors.warning.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      children: [
                        HotelCircleIcon(
                          icon: widget.hotel.policy.freeCancellation
                              ? Icons.check_circle
                              : Icons.info_outline,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            widget.hotel.policy.cancellationPolicy,
                            style: TextStyle(
                              fontSize: 13,
                              color: widget.hotel.policy.freeCancellation
                                  ? AppColors.success
                                  : AppColors.warning,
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
            Container(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 14,
                bottom: MediaQuery.of(context).padding.bottom + 14,
              ),
              decoration: BoxDecoration(
                color: AppColors.card,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadow,
                    blurRadius: 16,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Grand Total',
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                      Text(
                        'Rs. ${_grandTotal.toStringAsFixed(0)}',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.iconColor,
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
                        backgroundColor: AppColors.iconColor,
                        foregroundColor: AppColors.textLight,
                        disabledBackgroundColor: AppColors.border,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: AppColors.textLight,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              'Confirm & Continue',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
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

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _requestsController.dispose();
    super.dispose();
  }
}

class _BookingSummaryCard extends StatelessWidget {
  final HotelModel hotel;
  final RoomType roomType;
  final HotelSearchQuery query;

  const _BookingSummaryCard({
    required this.hotel,
    required this.roomType,
    required this.query,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: _HotelAdaptiveImage(
                  image: hotel.images.first,
                  width: 74,
                  height: 74,
                  fit: BoxFit.cover,
                  fallback: Container(
                    width: 74,
                    height: 74,
                    color: AppColors.circleBg,
                    child: const Icon(Icons.hotel, color: AppColors.iconColor),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hotel.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      roomType.name,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${query.adults} Adult${query.adults > 1 ? 's' : ''}${query.children > 0 ? ', ${query.children} Children' : ''} · ${query.rooms} Room${query.rooms > 1 ? 's' : ''}',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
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
              Expanded(
                child: _DateInfo(
                    label: 'Check-in', date: _formatDate(query.checkIn)),
              ),
              Container(width: 1, height: 36, color: AppColors.border),
              const SizedBox(width: 16),
              Expanded(
                child: _DateInfo(
                    label: 'Check-out', date: _formatDate(query.checkOut)),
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

  const _DateInfo({required this.label, required this.date});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
        const SizedBox(height: 3),
        Text(date,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              HotelCircleIcon(icon: icon, size: 32, iconSize: 16),
              const SizedBox(width: 8),
              Text(
                title,
                style:
                    const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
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
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;

  const _FormField({
    required this.controller,
    required this.label,
    required this.icon,
    required this.hint,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      inputFormatters: inputFormatters,
      validator: validator,
      decoration: _inputDecoration(label: label, hint: hint, icon: icon),
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;

  const _PriceRow({
    required this.label,
    required this.value,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: bold ? AppColors.textPrimary : AppColors.textSecondary,
                fontWeight: bold ? FontWeight.w700 : FontWeight.normal,
                fontSize: bold ? 15 : 13,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            value,
            style: TextStyle(
              color: bold ? AppColors.iconColor : AppColors.textPrimary,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              fontSize: bold ? 16 : 13,
            ),
          ),
        ],
      ),
    );
  }
}

InputDecoration _inputDecoration({
  String? label,
  required String hint,
  IconData? icon,
}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    hintStyle: TextStyle(color: AppColors.textSecondary, fontSize: 12),
    prefixIcon: icon == null
        ? null
        : Padding(
            padding: const EdgeInsets.all(8),
            child: HotelCircleIcon(icon: icon, size: 34, iconSize: 17),
          ),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: AppColors.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: AppColors.iconColor, width: 2),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.error),
    ),
    filled: true,
    fillColor: AppColors.background,
  );
}

BoxDecoration _cardDecoration() {
  return BoxDecoration(
    color: AppColors.card,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: AppColors.border),
    boxShadow: [
      BoxShadow(
        color: AppColors.shadow,
        blurRadius: 8,
        offset: const Offset(0, 2),
      ),
    ],
  );
}

class _HotelAdaptiveImage extends StatelessWidget {
  final String image;
  final double width;
  final double height;
  final BoxFit fit;
  final Widget fallback;

  const _HotelAdaptiveImage({
    required this.image,
    required this.width,
    required this.height,
    required this.fit,
    required this.fallback,
  });

  @override
  Widget build(BuildContext context) {
    if (image.startsWith('http')) {
      return Image.network(
        image,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => fallback,
      );
    }

    return Image.asset(
      image,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, __, ___) => fallback,
    );
  }
}

Route<T> _hotelFlowRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    pageBuilder: (_, __, ___) => page,
    transitionDuration: const Duration(milliseconds: 260),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    transitionsBuilder: (_, animation, __, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOut);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.04, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

String _formatDate(DateTime d) {
  const months = [
    '',
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${d.day} ${months[d.month]}, ${d.year}';
}
