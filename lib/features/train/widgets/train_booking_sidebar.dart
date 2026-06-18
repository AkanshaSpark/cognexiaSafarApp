import 'package:flutter/material.dart';

import 'package:cognexiai_safar/features/train/models/train_booking_pricing.dart';

class TrainBookingSidebar extends StatelessWidget {
  const TrainBookingSidebar({
    super.key,
    required this.boardingStation,
    required this.pricing,
    required this.isLoading,
    required this.error,
    required this.onBook,
  });

  final String boardingStation;
  final TrainBookingPricing pricing;
  final bool isLoading;
  final String error;
  final VoidCallback onBook;

  String _format(double value) => 'Rs ${value.toStringAsFixed(0)}';

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Booking Summary',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 14),
            _SummaryRow(label: 'Base fare', value: _format(pricing.baseFare)),
            _SummaryRow(
              label: 'Catering',
              value: _format(pricing.cateringCharge),
            ),
            _SummaryRow(
              label: 'Reservation',
              value: _format(pricing.reservationCharge),
            ),
            _SummaryRow(
              label: 'Superfast',
              value: _format(pricing.superfastCharge),
            ),
            _SummaryRow(label: 'Tax', value: _format(pricing.tax)),
            if (pricing.refundCharge > 0)
              _SummaryRow(
                label: 'Refund cover',
                value: _format(pricing.refundCharge),
              ),
            if (pricing.couponDiscount > 0)
              _SummaryRow(
                label: 'Coupon discount',
                value: '-${_format(pricing.couponDiscount)}',
                highlight: true,
              ),
            const Divider(height: 24),
            _SummaryRow(
              label: 'Per traveller',
              value: _format(pricing.totalPerTraveller),
              bold: true,
            ),
            _SummaryRow(
              label: 'Total (${pricing.travellerCount})',
              value: _format(pricing.totalPayable),
              bold: true,
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.train_outlined),
              title: const Text('Boarding station'),
              subtitle: Text(boardingStation),
            ),
            if (error.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  error,
                  style: const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: isLoading ? null : onBook,
                child: isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Book Ticket'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.bold = false,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool bold;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
      color: highlight ? const Color(0xFF18794E) : null,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(value, style: style),
        ],
      ),
    );
  }
}
