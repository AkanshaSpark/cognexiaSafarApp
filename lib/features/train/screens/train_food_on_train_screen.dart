import 'package:flutter/material.dart';

// ── Brand colours ─────────────────────────────────────────────────────────────
const _kOrange = Color(0xFFFF8C42);
const _kOrangeSoft = Color(0xFFFFF1E8);
const _kPageBg = Color(0xFFFFF6EE);

class TrainFoodOnTrainScreen extends StatefulWidget {
  const TrainFoodOnTrainScreen({super.key});

  @override
  State<TrainFoodOnTrainScreen> createState() => _FoodOnTrainScreenState();
}

class _FoodOnTrainScreenState extends State<TrainFoodOnTrainScreen>
    with SingleTickerProviderStateMixin {
  final _pnrController = TextEditingController();
  String _errorText = '';
  late final AnimationController _fadeCtrl;
  late final Animation<double> _fadeAnim;
  int _selectedProvider = 0;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
    _pnrController.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  void _orderNow() {
    final pnr = _pnrController.text.trim();
    if (pnr.isEmpty || pnr.length != 10 || !RegExp(r'^\d+$').hasMatch(pnr)) {
      setState(() => _errorText = 'Please enter a valid 10-digit PNR number');
      return;
    }
    setState(() => _errorText = '');
    final provider = _selectedProvider == 0 ? 'Zomato' : 'Swiggy';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$provider food ordering will be connected later')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kPageBg,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: Column(
          children: [
            const _HeroHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _SectionCard(
                      child: _ProviderSelector(
                        selected: _selectedProvider,
                        onChanged: (v) => setState(() => _selectedProvider = v),
                      ),
                    ),
                    const SizedBox(height: 14),
                    _SectionCard(
                      child: _PnrInputCard(
                        controller: _pnrController,
                        errorText: _errorText,
                        onChanged: (_) {
                          if (_errorText.isNotEmpty) {
                            setState(() => _errorText = '');
                          }
                        },
                      ),
                    ),
                    const SizedBox(height: 14),
                    const _SectionCard(child: _WhyBookSection()),
                    const SizedBox(height: 14),
                    _SectionCard(
                      child: _FulfilledBy(selectedProvider: _selectedProvider),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _OrderNowBar(onTap: _orderNow),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Generic Section Card
// ─────────────────────────────────────────────────────────────────────────────
class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: _kOrange.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Provider Selector (Zomato / Swiggy)
// ─────────────────────────────────────────────────────────────────────────────
class _ProviderSelector extends StatelessWidget {
  const _ProviderSelector({required this.selected, required this.onChanged});
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ORDER VIA',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Color(0xFF9AA4B5),
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _ProviderCard(
                  label: 'Zomato',
                  icon: Icons.restaurant_rounded,
                  color: const Color(0xFFE23744),
                  isSelected: selected == 0,
                  onTap: () => onChanged(0),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ProviderCard(
                  label: 'Swiggy',
                  icon: Icons.delivery_dining_rounded,
                  color: const Color(0xFFFC8019),
                  isSelected: selected == 1,
                  onTap: () => onChanged(1),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProviderCard extends StatefulWidget {
  const _ProviderCard({
    required this.label,
    required this.icon,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  State<_ProviderCard> createState() => _ProviderCardState();
}

class _ProviderCardState extends State<_ProviderCard> {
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
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
          decoration: BoxDecoration(
            color: widget.isSelected
                ? widget.color.withValues(alpha: 0.1)
                : (_hovered ? _kOrangeSoft : Colors.white),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: widget.isSelected
                  ? widget.color
                  : (_hovered
                      ? widget.color.withValues(alpha: 0.4)
                      : const Color(0xFFE8E8E8)),
              width: widget.isSelected ? 2 : 1,
            ),
            boxShadow: widget.isSelected
                ? [
                    BoxShadow(
                      color: widget.color.withValues(alpha: 0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    )
                  ]
                : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                widget.icon,
                color:
                    widget.isSelected ? widget.color : const Color(0xFF9AA4B5),
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: widget.isSelected
                      ? widget.color
                      : const Color(0xFF6B7A99),
                ),
              ),
              if (widget.isSelected) ...[
                const SizedBox(width: 6),
                Icon(Icons.check_circle_rounded,
                    color: widget.color, size: 16),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Hero Header
// ─────────────────────────────────────────────────────────────────────────────
class _HeroHeader extends StatelessWidget {
  const _HeroHeader();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.network(
              'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=800',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(color: _kOrange),
              loadingBuilder: (_, child, progress) =>
                  progress == null ? child : Container(color: _kOrange),
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xCC000000), Color(0x66000000)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    children: [
                      Builder(
                        builder: (ctx) => _HoverIconButton(
                          icon: Icons.arrow_back,
                          color: Colors.white,
                          onTap: () => Navigator.pop(ctx),
                        ),
                      ),
                      const Expanded(
                        child: Text(
                          'Food On Train',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 28),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: const [
                      _HeroIconChip(
                        icon: Icons.restaurant_menu_rounded,
                        label: 'Fresh Food',
                        iconBg: Color(0xFFFFD0A0),
                        iconColor: Color(0xFF8B5E3C),
                      ),
                      _HeroIconChip(
                        icon: Icons.delivery_dining_rounded,
                        label: 'Delivery',
                        iconBg: Colors.white,
                        iconColor: Color(0xFFFF8C42),
                      ),
                      _HeroIconChip(
                        icon: Icons.train_rounded,
                        label: 'On Train',
                        iconBg: Color(0xFFFFD0A0),
                        iconColor: Color(0xFF8B5E3C),
                      ),
                      _HeroIconChip(
                        icon: Icons.verified_rounded,
                        label: 'Trusted',
                        iconBg: Colors.white,
                        iconColor: Color(0xFF2F9E44),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Hero Icon Chip
// ─────────────────────────────────────────────────────────────────────────────
class _HeroIconChip extends StatelessWidget {
  const _HeroIconChip({
    required this.icon,
    required this.label,
    required this.iconBg,
    required this.iconColor,
  });
  final IconData icon;
  final String label;
  final Color iconBg;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: 26,
          backgroundColor: iconBg,
          child: Icon(icon, color: iconColor, size: 26),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PNR Input Card
// ─────────────────────────────────────────────────────────────────────────────
class _PnrInputCard extends StatefulWidget {
  const _PnrInputCard({
    required this.controller,
    required this.errorText,
    required this.onChanged,
  });
  final TextEditingController controller;
  final String errorText;
  final ValueChanged<String> onChanged;

  @override
  State<_PnrInputCard> createState() => _PnrInputCardState();
}

class _PnrInputCardState extends State<_PnrInputCard> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color:
              _focused ? _kOrange.withValues(alpha: 0.5) : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'ENTER PNR NUMBER',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Color(0xFF9AA4B5),
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 10),
            Focus(
              onFocusChange: (f) => setState(() => _focused = f),
              child: TextField(
                controller: widget.controller,
                onChanged: widget.onChanged,
                keyboardType: TextInputType.number,
                maxLength: 10,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A2340),
                  letterSpacing: 2,
                ),
                decoration: InputDecoration(
                  hintText: '• • • • • • • • • •',
                  hintStyle: TextStyle(
                    fontSize: 20,
                    color: Colors.grey.shade300,
                    letterSpacing: 4,
                  ),
                  border: InputBorder.none,
                  counterText: '',
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                  suffixIcon: _focused
                      ? const Icon(Icons.confirmation_number_outlined,
                          color: _kOrange, size: 22)
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Divider(height: 1, color: Color(0xFFEEEEEE)),
            const SizedBox(height: 8),
            if (widget.errorText.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline,
                        color: Colors.red, size: 14),
                    const SizedBox(width: 6),
                    Text(
                      widget.errorText,
                      style: const TextStyle(
                          color: Colors.red,
                          fontSize: 12,
                          fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            Text(
              'Search with a valid 10 digit PNR',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Why Book With Us
// ─────────────────────────────────────────────────────────────────────────────
class _WhyBookSection extends StatelessWidget {
  const _WhyBookSection();

  static const _benefits = [
    _Benefit(
      icon: Icons.delivery_dining_rounded,
      iconColor: Color(0xFFFF8C42),
      iconBg: Color(0xFFFFF1E8),
      title: 'Guaranteed On-Time Delivery',
      subtitle:
          'Enjoy meals delivered right to your train seat on time — or get a full refund.',
    ),
    _Benefit(
      icon: Icons.my_location_rounded,
      iconColor: Color(0xFF2F9E44),
      iconBg: Color(0xFFEBFBEE),
      title: 'Live Train Tracking',
      subtitle:
          'We monitor your train in real time to ensure your food arrives exactly when your train does.',
    ),
    _Benefit(
      icon: Icons.currency_rupee_rounded,
      iconColor: Color(0xFF1971C2),
      iconBg: Color(0xFFE7F5FF),
      title: 'Hassle-Free Cancellation',
      subtitle:
          'Cancel before preparation begins and receive a 100% refund, no questions asked.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: const BoxDecoration(
            color: _kOrangeSoft,
            borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
          ),
          child: const Text(
            'WHY BOOK WITH US',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
              color: _kOrange,
            ),
          ),
        ),
        ..._benefits.asMap().entries.map((e) {
          final isLast = e.key == _benefits.length - 1;
          return Column(
            children: [
              _BenefitTile(benefit: e.value),
              if (!isLast)
                const Divider(
                    height: 1,
                    indent: 16,
                    endIndent: 16,
                    color: Color(0xFFF5E6D8)),
            ],
          );
        }),
        const SizedBox(height: 4),
      ],
    );
  }
}

class _Benefit {
  const _Benefit({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
  });
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
}

class _BenefitTile extends StatefulWidget {
  const _BenefitTile({required this.benefit});
  final _Benefit benefit;

  @override
  State<_BenefitTile> createState() => _BenefitTileState();
}

class _BenefitTileState extends State<_BenefitTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        color: _hovered ? _kOrangeSoft : Colors.transparent,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: widget.benefit.iconBg,
                borderRadius: BorderRadius.circular(12),
                boxShadow: _hovered
                    ? [
                        BoxShadow(
                          color:
                              widget.benefit.iconColor.withValues(alpha: 0.2),
                          blurRadius: 8,
                        )
                      ]
                    : [],
              ),
              child: Icon(widget.benefit.icon,
                  color: widget.benefit.iconColor, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.benefit.title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A2340),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.benefit.subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.5,
                      color: Colors.grey.shade600,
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
}

// ─────────────────────────────────────────────────────────────────────────────
// Fulfilled By
// ─────────────────────────────────────────────────────────────────────────────
class _FulfilledBy extends StatelessWidget {
  const _FulfilledBy({required this.selectedProvider});
  final int selectedProvider;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      child: Column(
        children: [
          Text(
            'Fulfilled by',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                decoration: BoxDecoration(
                  color: selectedProvider == 0
                      ? const Color(0xFFE23744)
                      : const Color(0xFFF0F0F0),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'zomato',
                  style: TextStyle(
                    color:
                        selectedProvider == 0 ? Colors.white : Colors.grey,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                decoration: BoxDecoration(
                  color: selectedProvider == 1
                      ? const Color(0xFFFC8019)
                      : const Color(0xFFF0F0F0),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'swiggy',
                  style: TextStyle(
                    color:
                        selectedProvider == 1 ? Colors.white : Colors.grey,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Order Now Bottom Bar
// ─────────────────────────────────────────────────────────────────────────────
class _OrderNowBar extends StatefulWidget {
  const _OrderNowBar({required this.onTap});
  final VoidCallback onTap;

  @override
  State<_OrderNowBar> createState() => _OrderNowBarState();
}

class _OrderNowBarState extends State<_OrderNowBar> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          16, 12, 16, 12 + MediaQuery.of(context).padding.bottom),
      decoration: BoxDecoration(
        color: _kPageBg,
        boxShadow: [
          BoxShadow(
            color: _kOrange.withValues(alpha: 0.15),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: widget.onTap,
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            height: 54,
            transform: Matrix4.identity()..scale(_pressed ? 0.97 : 1.0),
            transformAlignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: _hovered
                    ? [const Color(0xFFE07A30), _kOrange]
                    : [_kOrange, const Color(0xFFFFB347)],
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: _kOrange.withValues(alpha: _hovered ? 0.45 : 0.3),
                  blurRadius: _hovered ? 20 : 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_bag_outlined,
                      color: Colors.white, size: 20),
                  SizedBox(width: 10),
                  Text(
                    'ORDER NOW',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Hover Icon Button
// ─────────────────────────────────────────────────────────────────────────────
class _HoverIconButton extends StatefulWidget {
  const _HoverIconButton({
    required this.icon,
    required this.color,
    required this.onTap,
  });
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  State<_HoverIconButton> createState() => _HoverIconButtonState();
}

class _HoverIconButtonState extends State<_HoverIconButton> {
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
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: _hovered
                ? Colors.white.withValues(alpha: 0.25)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(widget.icon, color: widget.color, size: 22),
        ),
      ),
    );
  }
}