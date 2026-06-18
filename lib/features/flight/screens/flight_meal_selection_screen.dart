import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class FlightMealSelectionScreen extends StatefulWidget {
  const FlightMealSelectionScreen({super.key});

  @override
  State<FlightMealSelectionScreen> createState() =>
      _FlightMealSelectionScreenState();
}

class _FlightMealSelectionScreenState extends State<FlightMealSelectionScreen> {
  static const List<_MealOption> _options = <_MealOption>[
    _MealOption(
      label: 'No Meal',
      description: 'Skip in-flight meal service.',
      price: 0,
      icon: Icons.no_food_rounded,
    ),
    _MealOption(
      label: 'Veg Meal',
      description: 'Fresh vegetarian meal box.',
      price: 200,
      icon: Icons.eco_rounded,
    ),
    _MealOption(
      label: 'Non-Veg Meal',
      description: 'Hearty non-veg meal box.',
      price: 250,
      icon: Icons.restaurant_menu_rounded,
    ),
  ];

  int _selectedIndex = 0;

  _MealOption get _selected => _options[_selectedIndex];

  Map<String, dynamic> get _routeArgs {
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map<String, dynamic>) {
      return args;
    }
    return const <String, dynamic>{};
  }

  String _priceLabel(int price) {
    if (price == 0) {
      return 'Free';
    }
    return '+${_formatAmount(price)}';
  }

  String _formatAmount(int amount) => '\u20B9$amount';

  void _onContinue() {
    Navigator.pushNamed(
      context,
      '/flight-baggage-selection',
      arguments: <String, dynamic>{
        ..._routeArgs,
        'meal': _selected.label,
        'mealPrice': _selected.price,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F8FF),
      appBar: AppBar(
        title: const Text('Select Meal'),
        backgroundColor: FlightBrandColors.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      bottomNavigationBar: _buildBottomCta(),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFDDEAF8)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.restaurant_rounded,
                      color: FlightBrandColors.primaryBlue,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        child: Text(
                          'Selected: ${_selected.label}',
                          key: ValueKey<String>(_selected.label),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    Text(
                      _selected.price == 0 ? 'Free' : _formatAmount(_selected.price),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: _selected.price == 0
                            ? Colors.blueGrey.shade600
                            : AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                itemCount: _options.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final option = _options[index];
                  final selected = index == _selectedIndex;
                  return _MealCard(
                    option: option,
                    selected: selected,
                    priceLabel: _priceLabel(option.price),
                    onTap: () {
                      setState(() {
                        _selectedIndex = index;
                      });
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomCta() {
    final priceText = _selected.price == 0 ? 'Free' : _formatAmount(_selected.price);

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFDDEAF8))),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: Text(
                      priceText,
                      key: ValueKey<String>(priceText),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                  Text(
                    _selected.label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.blueGrey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: _onContinue,
                style: ElevatedButton.styleFrom(
                  backgroundColor: FlightBrandColors.primaryBlue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 26),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Continue',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MealOption {
  final String label;
  final String description;
  final int price;
  final IconData icon;

  const _MealOption({
    required this.label,
    required this.description,
    required this.price,
    required this.icon,
  });
}

class _MealCard extends StatelessWidget {
  final _MealOption option;
  final bool selected;
  final String priceLabel;
  final VoidCallback onTap;

  const _MealCard({
    required this.option,
    required this.selected,
    required this.priceLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = selected ? AppTheme.primaryColor : const Color(0xFFDDEAF8);
    final fillColor = selected
        ? AppTheme.primaryColor.withValues(alpha: 0.06)
        : Colors.white;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: fillColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: selected ? 1.6 : 1),
          boxShadow: selected
              ? const [
                  BoxShadow(
                    color: Color(0x1A1A73E8),
                    blurRadius: 14,
                    offset: Offset(0, 8),
                  ),
                ]
              : const [
                  BoxShadow(
                    color: Color(0x0A000000),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              height: 44,
              width: 44,
              decoration: BoxDecoration(
                color: selected
                    ? AppTheme.primaryColor.withValues(alpha: 0.12)
                    : const Color(0xFFF2F8FF),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                option.icon,
                color: selected ? AppTheme.primaryColor : Colors.blueGrey.shade700,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          option.label,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        child: selected
                            ? Container(
                                key: const ValueKey<String>('selected'),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryColor.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: const Text(
                                  'Selected',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.primaryColor,
                                  ),
                                ),
                              )
                            : const SizedBox(
                                key: ValueKey<String>('unselected'),
                              ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    option.description,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.blueGrey.shade600,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    priceLabel,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: option.price == 0
                          ? Colors.blueGrey.shade700
                          : AppTheme.textPrimary,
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

