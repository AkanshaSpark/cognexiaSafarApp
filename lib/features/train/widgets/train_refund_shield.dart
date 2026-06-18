import 'package:flutter/material.dart';

import 'package:cognexiai_safar/features/train/models/train_refund_plan.dart';

class TrainRefundShield extends StatelessWidget {
  const TrainRefundShield({
    super.key,
    required this.selectedPlan,
    required this.totalPerTraveller,
    required this.onChanged,
  });

  final TrainRefundPlan selectedPlan;
  final double totalPerTraveller;
  final ValueChanged<TrainRefundPlan> onChanged;

  @override
  Widget build(BuildContext context) {
    final refundValue =
        totalPerTraveller - TrainRefundPlan.flex.chargePerTraveller;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      color: const Color(0xFFFFF7F2),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: const [
                Icon(Icons.verified_user_outlined, color: Color(0xFFFF8C42)),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Cancellation protection',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text('Choose a refund plan before you continue to payment.'),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _PlanCard(
                    title: TrainRefundPlan.flex.title,
                    subtitle:
                        'Refund up to Rs ${refundValue.toStringAsFixed(0)}',
                    isSelected: selectedPlan == TrainRefundPlan.flex,
                    onTap: () => onChanged(TrainRefundPlan.flex),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _PlanCard(
                    title: TrainRefundPlan.standard.title,
                    subtitle: TrainRefundPlan.standard.subtitle,
                    isSelected: selectedPlan == TrainRefundPlan.standard,
                    onTap: () => onChanged(TrainRefundPlan.standard),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? const Color(0xFFFF8C42) : Colors.black12,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isSelected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: const Color(0xFFFF8C42),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(subtitle),
          ],
        ),
      ),
    );
  }
}
