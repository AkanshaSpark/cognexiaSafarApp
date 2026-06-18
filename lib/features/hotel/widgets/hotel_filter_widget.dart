// ============================================================
//  hotel_filter_widget.dart
//  Filter bottom sheet for hotel results
// ============================================================

import 'package:cognexiai_safar/features/hotel/theme/hotel_app_theme.dart';
import 'package:cognexiai_safar/features/hotel/widgets/hotel_circle_icon.dart';
import 'package:flutter/material.dart';

typedef HotelFilterApply = void Function(double maxPrice, double minRating);

class HotelFilterWidget extends StatefulWidget {
  final double maxPrice;
  final double selectedPrice;
  final double selectedRating;
  final HotelFilterApply onApply;

  const HotelFilterWidget({
    super.key,
    required this.maxPrice,
    required this.selectedPrice,
    required this.selectedRating,
    required this.onApply,
  });

  static void show(
    BuildContext context, {
    required double maxPrice,
    required double selectedPrice,
    required double selectedRating,
    required HotelFilterApply onApply,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      builder: (_) => HotelFilterWidget(
        maxPrice: maxPrice,
        selectedPrice: selectedPrice,
        selectedRating: selectedRating,
        onApply: onApply,
      ),
    );
  }

  @override
  State<HotelFilterWidget> createState() => _HotelFilterWidgetState();
}

class _HotelFilterWidgetState extends State<HotelFilterWidget> {
  late double _selectedPrice;
  late double _selectedRating;

  double get _effectiveMaxPrice =>
      widget.maxPrice <= 0 ? 1000 : widget.maxPrice;

  @override
  void initState() {
    super.initState();
    _selectedPrice =
        widget.selectedPrice <= 0 ? _effectiveMaxPrice : widget.selectedPrice;
    _selectedRating = widget.selectedRating;
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.62,
      maxChildSize: 0.88,
      minChildSize: 0.42,
      builder: (_, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 12, 14),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Filters',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _resetFilters,
                      child: const Text('Reset'),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: AppColors.border),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                  children: [
                    const _SectionTitle(title: 'Price Range'),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Up to',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '\u20B9${_selectedPrice.round()}',
                          style: const TextStyle(
                            color: AppColors.iconColor,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: AppColors.iconColor,
                        inactiveTrackColor: AppColors.border,
                        thumbColor: AppColors.iconColor,
                        overlayColor: AppColors.circleBg,
                      ),
                      child: Slider(
                        value: _selectedPrice
                            .clamp(0, _effectiveMaxPrice)
                            .toDouble(),
                        min: 0,
                        max: _effectiveMaxPrice,
                        divisions: _effectiveMaxPrice >= 1000 ? 100 : null,
                        label: '\u20B9${_selectedPrice.round()}',
                        onChanged: (value) =>
                            setState(() => _selectedPrice = value),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const _SectionTitle(title: 'Minimum Rating'),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [0.0, 4.0, 4.3, 4.5, 4.7].map((rating) {
                        final selected = _selectedRating == rating;
                        return ChoiceChip(
                          selected: selected,
                          onSelected: (_) =>
                              setState(() => _selectedRating = rating),
                          avatar: rating == 0
                              ? null
                              : HotelCircleIcon(
                                  icon: Icons.star,
                                  size: 22,
                                  iconSize: 11,
                                  padding: EdgeInsets.all(5),
                                ),
                          label: Text(
                            rating == 0
                                ? 'Any'
                                : '${rating.toStringAsFixed(1)}+',
                          ),
                          selectedColor: Colors.purple,
                          backgroundColor: AppColors.card,
                          labelStyle: TextStyle(
                            color: selected
                                ? AppColors.textLight
                                : AppColors.textSecondary,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                          side: BorderSide(
                            color: selected
                                ? AppColors.iconColor
                                : AppColors.border,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 12,
                  bottom: MediaQuery.of(context).padding.bottom + 20,
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _applyFilters,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.iconColor,
                      foregroundColor: AppColors.textLight,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Apply Filters',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _resetFilters() {
    setState(() {
      _selectedPrice = _effectiveMaxPrice;
      _selectedRating = 0;
    });
  }

  void _applyFilters() {
    widget.onApply(_selectedPrice, _selectedRating);
    Navigator.pop(context);
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 16,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}
