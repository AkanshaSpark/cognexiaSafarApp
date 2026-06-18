import 'package:flutter/material.dart';

class ProcessingPaymentDialog extends StatelessWidget {
  const ProcessingPaymentDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: Dialog(
        backgroundColor: const Color(0xFFF5F0FF),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 60,
                width: 60,
                child: CircularProgressIndicator(
                  strokeWidth: 5,
                  valueColor: AlwaysStoppedAnimation(Color(0xFF8B5CF6)),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Processing Payment...',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF6D28D9),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Please wait while we confirm your payment.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF6D28D9), fontSize: 15),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
