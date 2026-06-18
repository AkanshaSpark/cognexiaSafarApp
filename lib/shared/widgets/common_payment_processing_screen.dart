import 'dart:math';

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../flight_itinerary_screen.dart';

class CommonPaymentProcessingScreen extends StatefulWidget {
  final String amount;
  final String bookingType;
  final String paymentMethod;
  final String journeyDetails;
  final Widget? successScreen;
  final WidgetBuilder? successScreenBuilder;

  const CommonPaymentProcessingScreen({
    super.key,
    required this.amount,
    required this.bookingType,
    required this.paymentMethod,
    this.journeyDetails = '',
    this.successScreen,
    this.successScreenBuilder,
  });

  @override
  State<CommonPaymentProcessingScreen> createState() =>
      _CommonPaymentProcessingScreenState();
}

class _CommonPaymentProcessingScreenState
    extends State<CommonPaymentProcessingScreen> {
  bool _isProcessing = true;
  bool _isSuccess = false;

  @override
  void initState() {
    super.initState();
    _simulatePayment();
  }

  Future<void> _simulatePayment() async {
    setState(() {
      _isProcessing = true;
    });

    final random = Random();
    final delaySeconds = 3 + random.nextInt(2); // 3-4 seconds
    await Future<void>.delayed(Duration(seconds: delaySeconds));
    if (!mounted) return;

    final success = random.nextInt(100) < 80; // 80% success

    if (success) {
      setState(() {
        _isProcessing = false;
        _isSuccess = true;
      });

      await Future<void>.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) =>
              widget.successScreenBuilder?.call(context) ??
              widget.successScreen ??
              FlightItineraryScreen(
                totalAmount: widget.amount,
                journeyDetails: widget.journeyDetails.isEmpty
                    ? 'Journey details unavailable'
                    : widget.journeyDetails,
              ),
        ),
      );
      return;
    }

    setState(() {
      _isProcessing = false;
      _isSuccess = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FE),
      appBar: AppBar(
        title: Text('${_titleCase(widget.bookingType)} Payment'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: _isProcessing ? _processingView() : _resultView(),
        ),
      ),
    );
  }

  Widget _processingView() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(
          height: 54,
          width: 54,
          child: CircularProgressIndicator(strokeWidth: 3),
        ),
        const SizedBox(height: 16),
        const Text(
          'Processing Payment',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Method: ${widget.paymentMethod.toUpperCase()}',
          style: const TextStyle(
            fontSize: 12,
            color: AppTheme.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Amount: ₹${widget.amount}',
          style: const TextStyle(
            fontSize: 15,
            color: AppTheme.primaryColor,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _resultView() {
    if (_isSuccess) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.check_circle_rounded,
            color: Colors.green.shade600,
            size: 54,
          ),
          const SizedBox(height: 10),
          const Text(
            'Payment Successful',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppTheme.textPrimary,
            ),
          ),
        ],
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline_rounded,
              color: Colors.red.shade500, size: 52),
          const SizedBox(height: 10),
          const Text(
            'Payment Failed',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'We could not complete your transaction. Please try again.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Colors.blueGrey.shade600,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: _simulatePayment,
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Try Again',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.primaryColor,
                    side: const BorderSide(color: AppTheme.primaryColor),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Change Payment Method',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _titleCase(String raw) {
    if (raw.trim().isEmpty) return 'Booking';
    final lower = raw.trim().toLowerCase();
    return lower[0].toUpperCase() + lower.substring(1);
  }
}
