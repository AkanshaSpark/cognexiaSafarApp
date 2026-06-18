import 'package:flutter/material.dart';

class TrainOffersSection extends StatelessWidget {
  const TrainOffersSection({
    super.key,
    required this.couponEnabled,
    required this.couponController,
    required this.couponMessage,
    required this.couponApplied,
    required this.selectedState,
    required this.saveBillingDetails,
    required this.acceptTerms,
    required this.onCouponToggle,
    required this.onCouponChanged,
    required this.onCouponApply,
    required this.onStateChanged,
    required this.onSaveBillingChanged,
    required this.onTermsChanged,
    required this.onAdvisoryTap,
  });

  final bool couponEnabled;
  final TextEditingController couponController;
  final String couponMessage;
  final bool couponApplied;
  final String selectedState;
  final bool saveBillingDetails;
  final bool acceptTerms;
  final ValueChanged<bool> onCouponToggle;
  final ValueChanged<String> onCouponChanged;
  final VoidCallback onCouponApply;
  final ValueChanged<String> onStateChanged;
  final ValueChanged<bool> onSaveBillingChanged;
  final ValueChanged<bool> onTermsChanged;
  final VoidCallback onAdvisoryTap;

  static const List<String> states = [
    'Delhi',
    'Maharashtra',
    'Karnataka',
    'Gujarat',
  ];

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
              'Offers & Policies',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              value: couponEnabled,
              onChanged: onCouponToggle,
              title: const Text('Apply coupon'),
              subtitle: const Text(
                'Use code TRAIN50 for a flat Rs 50 discount',
              ),
            ),
            if (couponEnabled) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: couponController,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(
                        labelText: 'Coupon code',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: onCouponChanged,
                    ),
                  ),
                  const SizedBox(width: 10),
                  FilledButton.tonal(
                    onPressed: onCouponApply,
                    child: const Text('Apply'),
                  ),
                ],
              ),
              if (couponMessage.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    couponMessage,
                    style: TextStyle(
                      color:
                          couponApplied ? const Color(0xFF18794E) : Colors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              key: ValueKey(selectedState),
              initialValue: selectedState,
              decoration: const InputDecoration(
                labelText: 'Billing state',
                border: OutlineInputBorder(),
              ),
              items: states
                  .map(
                    (state) => DropdownMenuItem<String>(
                      value: state,
                      child: Text(state),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  onStateChanged(value);
                }
              },
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: saveBillingDetails,
              onChanged: (value) => onSaveBillingChanged(value ?? false),
              title: const Text('Save billing details for next booking'),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFF8C42), Color(0xFFFFB57A)],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  // 🚂 Train Icon
                  const Icon(Icons.train, color: Colors.white, size: 36),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'FLAT 10% OFF',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 18,
                          ),
                        ),
                        Text(
                          'On Train Bookings',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: onAdvisoryTap,
                    style: TextButton.styleFrom(foregroundColor: Colors.white),
                    child: const Text('Know More'),
                  ),
                ],
              ),
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: acceptTerms,
              onChanged: (value) => onTermsChanged(value ?? false),
              title: const Text(
                'I accept the fare rules and cancellation policy',
              ),
              controlAffinity: ListTileControlAffinity.leading,
            ),
          ],
        ),
      ),
    );
  }
}
