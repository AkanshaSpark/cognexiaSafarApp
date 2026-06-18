import 'package:flutter/material.dart';
import 'package:cognexiai_safar/features/train/widgets/train_search_form.dart';
import 'package:cognexiai_safar/features/train/widgets/train_info_section.dart';

const _kOrange     = Color(0xFFFF8C42);
const _kOrangeSoft = Color(0xFFFFF1E8);

class TrainHeroSection extends StatelessWidget {
  const TrainHeroSection({
    super.key,
    required this.fromCode,
    required this.fromCity,
    required this.toCode,
    required this.toCity,
    required this.travelDate,
    required this.selectedClass,
    required this.onFromChanged,
    required this.onToChanged,
    required this.onSwap,
    required this.onDateChanged,
    required this.onClassChanged,
    required this.onSearch,
    required this.onInfoTap,
  });

  final String fromCode, fromCity, toCode, toCity, selectedClass;
  final DateTime travelDate;
  final void Function(String, String) onFromChanged;
  final void Function(String, String) onToChanged;
  final VoidCallback onSwap, onSearch;
  final ValueChanged<DateTime> onDateChanged;
  final ValueChanged<String> onClassChanged, onInfoTap;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TrainSearchForm(
            fromCode: fromCode, fromCity: fromCity,
            toCode: toCode, toCity: toCity,
            travelDate: travelDate, selectedClass: selectedClass,
            onFromChanged: onFromChanged, onToChanged: onToChanged,
            onSwap: onSwap, onDateChanged: onDateChanged,
            onClassChanged: onClassChanged, onSearch: onSearch,
          ),
          TrainInfoSection(onTap: onInfoTap),
        ],
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// QuickActionItem — simple hover: orange fill + white icon (matches image 3)
// ─────────────────────────────────────────────────────────────────────────────
class QuickActionItem extends StatefulWidget {
  const QuickActionItem({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.showNew = false,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool showNew;

  @override
  State<QuickActionItem> createState() => _QuickActionItemState();
}

class _QuickActionItemState extends State<QuickActionItem> {
  bool _hovered = false;
  bool _pressed = false;

  bool get _active => _hovered || _pressed;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit:  (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        onTapDown:   (_) => setState(() => _pressed = true),
        onTapUp:     (_) => setState(() => _pressed = false),
        onTapCancel: ()  => setState(() => _pressed = false),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: 52, height: 52,
                  decoration: BoxDecoration(
                    // orange fill on hover, soft orange when idle
                    color: _active ? _kOrange : _kOrangeSoft,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    widget.icon,
                    color: _active ? Colors.white : _kOrange,
                    size: 24,
                  ),
                ),
                if (widget.showNew)
                  Positioned(
                    top: -4, right: -4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 5, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2E7D32),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text('NEW',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 8,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              widget.label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: _active ? FontWeight.w700 : FontWeight.w600,
                color: _active ? _kOrange : const Color(0xFF1A2340),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}