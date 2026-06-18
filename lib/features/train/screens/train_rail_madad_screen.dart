import 'package:flutter/material.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Main Rail Madad Screen
// ─────────────────────────────────────────────────────────────────────────────
class TrainRailMadadScreen extends StatelessWidget {
  const TrainRailMadadScreen({super.key});

  static final _helplines = [
    _HelplineData(
      number: '139',
      title: 'Security / Medical',
      subtitle: 'Railway helpline',
      icon: Icons.local_hospital_rounded,
      color: const Color(0xFFFF8C42),
    ),
    _HelplineData(
      number: '182',
      title: 'Women Safety',
      subtitle: 'Women helpline',
      icon: Icons.female_rounded,
      color: const Color(0xFFD63384),
    ),
    _HelplineData(
      number: '100',
      title: 'Police',
      subtitle: 'Emergency number',
      icon: Icons.local_police_rounded,
      color: const Color(0xFF1565C0),
    ),
    _HelplineData(
      number: '108',
      title: 'Ambulance',
      subtitle: 'Medical emergency',
      icon: Icons.emergency_rounded,
      color: const Color(0xFF2E7D32),
    ),
    _HelplineData(
      number: '1098',
      title: 'Child Helpline',
      subtitle: 'Child trafficking',
      icon: Icons.child_care_rounded,
      color: const Color(0xFF6A1B9A),
    ),
    _HelplineData(
      number: '112',
      title: 'National SOS',
      subtitle: 'All emergencies',
      icon: Icons.sos_rounded,
      color: const Color(0xFFC62828),
    ),
  ];

  static final _categories = [
    _GrievanceCategory(
      title: 'TRAIN',
      icon: Icons.train_rounded,
      items: [
        _GrievanceItem('Cleanliness in Train',
            'Report unclean coaches, dirty toilets or foul odour inside trains.'),
        _GrievanceItem('Staff Behaviour',
            'Report rude or unprofessional conduct by railway staff or TTE.'),
        _GrievanceItem('Catering & Vending Services',
            'Complain about food quality, overcharging, or unavailability of food.'),
        _GrievanceItem('Electrical Equipment',
            'Report non-functional fans, lights, or charging points in coaches.'),
        _GrievanceItem('Coach Maintenance',
            'Report broken seats, windows, doors or coach infrastructure issues.'),
        _GrievanceItem('Bedroll / Linen',
            'Report non-provision or poor quality of bedroll and linen.'),
      ],
    ),
    _GrievanceCategory(
      title: 'STATION',
      icon: Icons.location_city_rounded,
      items: [
        _GrievanceItem('Cleanliness at Station',
            'Report dirty platforms, waiting areas, or station premises.'),
        _GrievanceItem('Drinking Water',
            'Report non-availability or contamination of drinking water at stations.'),
        _GrievanceItem('Platform Facilities',
            'Report broken benches, lack of signage, or inadequate seating.'),
        _GrievanceItem('Security',
            'Report security concerns or suspicious activity at stations.'),
        _GrievanceItem('Waiting Room',
            'Report unclean or non-functional waiting rooms and retiring rooms.'),
        _GrievanceItem('Toilet',
            'Report dirty, broken, or locked toilets at railway stations.'),
      ],
    ),
    _GrievanceCategory(
      title: 'APPRECIATION / RAIL ANUBHAV',
      icon: Icons.thumb_up_rounded,
      items: [
        _GrievanceItem('Appreciate Railway Staff',
            'Share positive feedback about helpful or courteous railway employees.'),
        _GrievanceItem('Share Your Experience',
            'Tell us about your overall journey experience on Indian Railways.'),
        _GrievanceItem('Rate Your Journey',
            'Rate cleanliness, punctuality and service quality of your trip.'),
      ],
    ),
    _GrievanceCategory(
      title: 'TRACK YOUR CONCERN',
      icon: Icons.track_changes_rounded,
      items: [
        _GrievanceItem('Enter Complaint Number',
            'Use your registered complaint number to track the current status of your grievance.'),
      ],
    ),
    _GrievanceCategory(
      title: 'SUGGESTIONS',
      icon: Icons.lightbulb_outline_rounded,
      items: [
        _GrievanceItem('General Suggestions',
            'Share ideas to improve railway travel experience for passengers.'),
        _GrievanceItem('Facility Improvement',
            'Suggest improvements to station facilities, signage, or accessibility.'),
        _GrievanceItem('Service Enhancement',
            'Propose improvements to train services, ticketing, or catering.'),
      ],
    ),
  ];

  void _call(BuildContext context, String number) {
    // TODO: Connect real API later
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Helpline $number will be connected later')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // ← CHANGED from Color(0xFFF5F5F5)
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF8C42),
        elevation: 0,
        leading: _HoverBackButton(onTap: () => Navigator.pop(context)),
        title: const Text(
          'Rail Madad',
          style: TextStyle(
              color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          // ── Header ──────────────────────────────────────────────────────
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF8C42), Color(0xFFFF8C42)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFF8C42).withValues(alpha: 0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.support_agent,
                      color: Colors.white, size: 36),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'RailMadad',
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFFFF8C42)),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'For Inquiry, Assistance & Grievance Redressal',
                        style:
                            TextStyle(fontSize: 12, color: Color(0xFF6B7A99)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Emergency Helplines label ──
                const Padding(
                  padding: EdgeInsets.only(left: 4, bottom: 10),
                  child: Text(
                    'EMERGENCY HELPLINES',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFFF8C42),
                      letterSpacing: 1.2,
                    ),
                  ),
                ),

                // ── 3-column grid ──────────────────────────────────────
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.75,
                  ),
                  itemCount: _helplines.length,
                  itemBuilder: (context, i) => _HelplineGridCard(
                    data: _helplines[i],
                    onTap: () => _call(context, _helplines[i].number),
                  ),
                ),

                const SizedBox(height: 24),

                // ── Grievance categories label ──
                const Padding(
                  padding: EdgeInsets.only(left: 4, bottom: 10),
                  child: Text(
                    'GRIEVANCE CATEGORIES',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFFF8C42),
                      letterSpacing: 1.2,
                    ),
                  ),
                ),

                // ── Category cards ─────────────────────────────────────
                ...List.generate(_categories.length, (i) {
                  return _GrievanceCategoryCard(
                    category: _categories[i],
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => GrievanceDetailScreen(
                          category: _categories[i],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Helpline Grid Card
// ─────────────────────────────────────────────────────────────────────────────
class _HelplineGridCard extends StatefulWidget {
  const _HelplineGridCard({required this.data, required this.onTap});
  final _HelplineData data;
  final VoidCallback onTap;

  @override
  State<_HelplineGridCard> createState() => _HelplineGridCardState();
}

class _HelplineGridCardState extends State<_HelplineGridCard> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          transform: Matrix4.identity()..scale(_pressed ? 0.95 : 1.0),
          transformAlignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _hovered
                  ? widget.data.color.withValues(alpha: 0.4)
                  : const Color(0xFFEEEEEE),
              width: _hovered ? 1.5 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: _hovered
                    ? widget.data.color.withValues(alpha: 0.15)
                    : Colors.black.withValues(alpha: 0.05),
                blurRadius: _hovered ? 14 : 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: _hovered
                      ? widget.data.color
                      : widget.data.color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  widget.data.icon,
                  color: _hovered ? Colors.white : widget.data.color,
                  size: 22,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: widget.data.color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  widget.data.number,
                  style: TextStyle(
                    color: widget.data.color,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  widget.data.title,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A2340),
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 2),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  widget.data.subtitle,
                  style: const TextStyle(
                    fontSize: 9,
                    color: Color(0xFF9AA4B5),
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 4),
              Icon(
                Icons.phone_rounded,
                color: widget.data.color.withValues(alpha: 0.6),
                size: 14,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Grievance Category Card
// ─────────────────────────────────────────────────────────────────────────────
class _GrievanceCategoryCard extends StatefulWidget {
  const _GrievanceCategoryCard({required this.category, required this.onTap});
  final _GrievanceCategory category;
  final VoidCallback onTap;

  @override
  State<_GrievanceCategoryCard> createState() => _GrievanceCategoryCardState();
}

class _GrievanceCategoryCardState extends State<_GrievanceCategoryCard> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          margin: const EdgeInsets.only(bottom: 10),
          transform: Matrix4.identity()..scale(_pressed ? 0.98 : 1.0),
          transformAlignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _hovered
                  ? const Color(0xFFFF8C42).withValues(alpha: 0.5)
                  : const Color(0xFFEEEEEE),
              width: _hovered ? 1.5 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: _hovered
                    ? const Color(0xFFFF8C42).withValues(alpha: 0.1)
                    : Colors.black.withValues(alpha: 0.04),
                blurRadius: _hovered ? 14 : 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: _hovered
                        ? const Color(0xFFFF8C42)
                        : const Color(0xFFFFF1E8),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    widget.category.icon,
                    color: _hovered ? Colors.white : const Color(0xFFFF8C42),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.category.title,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A2340),
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${widget.category.items.length} options available',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF9AA4B5),
                        ),
                      ),
                    ],
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  child: Icon(
                    Icons.chevron_right_rounded,
                    color: _hovered
                        ? const Color(0xFFFF8C42)
                        : const Color(0xFFCCCCCC),
                    size: 22,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Grievance Detail Screen
// ─────────────────────────────────────────────────────────────────────────────
class GrievanceDetailScreen extends StatelessWidget {
  const GrievanceDetailScreen({super.key, required this.category});
  final _GrievanceCategory category;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // ← CHANGED from Color(0xFFF5F5F5)
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 255, 140, 66),
        elevation: 0,
        leading: _HoverBackButton(onTap: () => Navigator.pop(context)),
        title: Text(
          category.title,
          style: const TextStyle(
              color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFF8C42), Color(0xFFFFB347)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(category.icon, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Select a sub-category to raise your concern',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          const Text(
            'AVAILABLE OPTIONS',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Color(0xFFFF8C42),
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 10),

          ...category.items.map((item) => _GrievanceDetailCard(item: item)),
        ],
      ),
    );
  }
}

class _GrievanceDetailCard extends StatefulWidget {
  const _GrievanceDetailCard({required this.item});
  final _GrievanceItem item;

  @override
  State<_GrievanceDetailCard> createState() => _GrievanceDetailCardState();
}

class _GrievanceDetailCardState extends State<_GrievanceDetailCard> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('${widget.item.title} selected'),
            backgroundColor: const Color(0xFFFF8C42),
          ));
        },
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          margin: const EdgeInsets.only(bottom: 10),
          transform: Matrix4.identity()..scale(_pressed ? 0.98 : 1.0),
          transformAlignment: Alignment.center,
          decoration: BoxDecoration(
            color: _hovered ? const Color(0xFFFFF7F2) : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _hovered
                  ? const Color(0xFFFF8C42).withValues(alpha: 0.5)
                  : const Color(0xFFEEEEEE),
              width: _hovered ? 1.5 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: _hovered
                    ? const Color(0xFFFF8C42).withValues(alpha: 0.1)
                    : Colors.black.withValues(alpha: 0.04),
                blurRadius: _hovered ? 12 : 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(top: 5),
                  decoration: BoxDecoration(
                    color: _hovered
                        ? const Color(0xFFFF8C42)
                        : const Color(0xFFCCCCCC),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.item.title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: _hovered
                              ? const Color(0xFFFF8C42)
                              : const Color(0xFF1A2340),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        widget.item.description,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF6B7A99),
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: _hovered
                      ? const Color(0xFFFF8C42)
                      : const Color(0xFFCCCCCC),
                  size: 14,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Data models
// ─────────────────────────────────────────────────────────────────────────────
class _HelplineData {
  const _HelplineData({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });
  final String number;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
}

class _GrievanceCategory {
  const _GrievanceCategory({
    required this.title,
    required this.icon,
    required this.items,
  });
  final String title;
  final IconData icon;
  final List<_GrievanceItem> items;
}

class _GrievanceItem {
  const _GrievanceItem(this.title, this.description);
  final String title;
  final String description;
}

// ─────────────────────────────────────────────────────────────────────────────
// Hover Back Button
// ─────────────────────────────────────────────────────────────────────────────
class _HoverBackButton extends StatefulWidget {
  const _HoverBackButton({required this.onTap});
  final VoidCallback onTap;

  @override
  State<_HoverBackButton> createState() => _HoverBackButtonState();
}

class _HoverBackButtonState extends State<_HoverBackButton> {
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
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _hovered
                ? Colors.white.withValues(alpha: 0.2)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.arrow_back, color: Colors.white, size: 22),
        ),
      ),
    );
  }
}