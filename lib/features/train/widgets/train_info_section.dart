import 'package:flutter/material.dart';

import 'package:cognexiai_safar/features/train/screens/train_schedule_screen.dart';
import 'package:cognexiai_safar/features/train/screens/train_irctc_updates_screen.dart';
import 'package:cognexiai_safar/features/train/screens/train_availability_screen.dart';
import 'package:cognexiai_safar/features/train/screens/train_food_on_train_screen.dart';
import 'package:cognexiai_safar/features/train/screens/train_coach_position_screen.dart';
import 'package:cognexiai_safar/features/train/screens/train_rail_madad_screen.dart';
import 'package:cognexiai_safar/features/train/screens/train_live_train_status_screen.dart';
import 'package:cognexiai_safar/features/train/screens/train_pnr_status_screen.dart';

const _kOrange = Color(0xFFFF8C42);
const _kOrangeHint = Color(0xFFFFF1E8);
const _kLabelColor = Color(0xFF555555);

class TrainInfoSection extends StatelessWidget {
  const TrainInfoSection({super.key, required this.onTap});

  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final cols = width >= 560 ? 6 : 3;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Get more info for your train journey',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Color(0xFF2B2B2B),
          ),
        ),
        const SizedBox(height: 14),

        // ── PNR + Live Train chips ──────────────────────────────────────
        Row(
          children: [
            Expanded(
              child: _ChipCard(
                icon: Icons.confirmation_number_outlined,
                label: 'Check PNR\nStatus',
                // ← Now navigates directly to PNR screen
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const TrainPnrStatusScreen()),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ChipCard(
                icon: Icons.radar_outlined,
                label: 'Live Train\nStatus',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const TrainLiveTrainStatusScreen()),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 18),

        // ── 6 quick-action icon grid ────────────────────────────────────
        Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFFFE0CC), width: 1.2),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x08FF8C42),
                  blurRadius: 8,
                  offset: Offset(0, 2)),
            ],
          ),
          child: GridView.count(
            crossAxisCount: cols,
            childAspectRatio: 0.86,
            crossAxisSpacing: 8,
            mainAxisSpacing: 10,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _QuickIcon(
                icon: Icons.alt_route_rounded,
                label: 'Train\nSchedule',
                isNew: false,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const TrainScheduleScreen(),
                  ),
                ),
              ),
              _QuickIcon(
                icon: Icons.campaign_outlined,
                label: 'IRCTC\nUpdates',
                isNew: false,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const TrainIrctcUpdatesScreen(),
                  ),
                ),
              ),
              _QuickIcon(
                icon: Icons.calendar_view_month_rounded,
                label: 'Train\nAvailability',
                isNew: false,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const TrainAvailabilityScreen(),
                  ),
                ),
              ),
              _QuickIcon(
                icon: Icons.restaurant_menu_rounded,
                label: 'Food on\nTrain',
                isNew: false,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const TrainFoodOnTrainScreen(),
                  ),
                ),
              ),
              _QuickIcon(
                icon: Icons.view_in_ar_outlined,
                label: 'Coach\nPosition',
                isNew: false,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const TrainCoachPositionScreen(),
                  ),
                ),
              ),
              _QuickIcon(
                icon: Icons.support_agent_outlined,
                label: 'Rail\nMadad',
                isNew: false,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const TrainRailMadadScreen(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Chip Card ─────────────────────────────────────────────────────────────────
class _ChipCard extends StatefulWidget {
  const _ChipCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  State<_ChipCard> createState() => _ChipCardState();
}

class _ChipCardState extends State<_ChipCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: _hovered ? _kOrangeHint : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _hovered ? _kOrange : const Color(0xFFFFD9BF),
              width: 1.2,
            ),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x08FF8C42),
                  blurRadius: 6,
                  offset: Offset(0, 1)),
            ],
          ),
          child: Row(
            children: [
              Icon(widget.icon, color: _kOrange, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  widget.label,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF343434),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Quick Icon ────────────────────────────────────────────────────────────────
class _QuickIcon extends StatefulWidget {
  const _QuickIcon({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isNew = false,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isNew;

  @override
  State<_QuickIcon> createState() => _QuickIconState();
}

class _QuickIconState extends State<_QuickIcon> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _hovered ? _kOrangeHint : Colors.white,
                    border: Border.all(
                      color: _hovered ? _kOrange : const Color(0xFFFFD9BF),
                      width: 1.4,
                    ),
                    boxShadow: _hovered
                        ? [
                            BoxShadow(
                              color: _kOrange.withValues(alpha: 0.15),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            )
                          ]
                        : [
                            const BoxShadow(
                              color: Color(0x0AFF8C42),
                              blurRadius: 4,
                              offset: Offset(0, 1),
                            )
                          ],
                  ),
                  child: Icon(widget.icon, color: _kOrange, size: 24),
                ),
                if (widget.isNew)
                  Positioned(
                    top: -4,
                    right: -6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF4CAF50),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'NEW',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 7,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              widget.label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                height: 1.25,
                fontWeight: _hovered ? FontWeight.w600 : FontWeight.w400,
                color: _hovered ? _kOrange : _kLabelColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// diu