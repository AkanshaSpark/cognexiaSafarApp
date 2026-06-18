import 'package:flutter/material.dart';

import '../../../core/services/offers_api_service.dart';
import '../constants/app_constants.dart';
import '../models/offer_model.dart';

class SpecialSavingsScreen extends StatefulWidget {
  const SpecialSavingsScreen({
    super.key,
    this.initialCategory = 'On the Rise',
  });

  final String initialCategory;

  @override
  State<SpecialSavingsScreen> createState() => _SpecialSavingsScreenState();
}

class _SpecialSavingsScreenState extends State<SpecialSavingsScreen> {
  static const Color _primaryBlue = Color(0xFF1565C0);
  static const Color _pageBackground = Color(0xFFF5F7FA);

  final OffersApiService _offersApiService = OffersApiService();
  List<OfferModel> _offers = const [];
  bool _isLoadingOffers = false;
  String? _offersError;
  int _selectedSavingsTab = 0;
  int _offersRequestId = 0;

  final List<String> _savingsTabs = const [
    'On the Rise',
    AppConstants.flights,
    AppConstants.hotels,
    AppConstants.buses,
    AppConstants.trains,
    AppConstants.holidays,
    AppConstants.cabs,
  ];

  @override
  void initState() {
    super.initState();
    final initialTab = _savingsTabs.indexOf(widget.initialCategory);
    if (initialTab >= 0) {
      _selectedSavingsTab = initialTab;
    }
    _fetchSavingsOffers(_savingsTabs[_selectedSavingsTab]);
  }

  Future<void> _fetchSavingsOffers(String category) async {
    final requestId = ++_offersRequestId;
    setState(() {
      _isLoadingOffers = true;
      _offersError = null;
    });

    try {
      final offers = await _offersApiService.fetchOffers(category);
      if (!mounted || requestId != _offersRequestId) {
        return;
      }
      setState(() {
        _offers = offers;
        _isLoadingOffers = false;
      });
    } catch (_) {
      if (!mounted || requestId != _offersRequestId) {
        return;
      }
      setState(() {
        _offers = const [];
        _isLoadingOffers = false;
        _offersError = 'Unable to load. Tap to retry';
      });
    }
  }

  @override
  void dispose() {
    _offersApiService.dispose();
    super.dispose();
  }

  void _showOfferSnackBar() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Offer details coming soon!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedTabLabel = _savingsTabs[_selectedSavingsTab];

    return Scaffold(
      backgroundColor: _pageBackground,
      appBar: AppBar(
        title: const Text('Special Savings'),
        backgroundColor: _primaryBlue,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            height: 56,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemBuilder: (context, index) {
                final label = _savingsTabs[index];
                final isSelected = _selectedSavingsTab == index;
                return InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () {
                    if (_selectedSavingsTab == index) {
                      return;
                    }
                    setState(() {
                      _selectedSavingsTab = index;
                    });
                    _fetchSavingsOffers(label);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected ? _primaryBlue : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color:
                            isSelected ? _primaryBlue : const Color(0xFFD8DEE6),
                      ),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        color:
                            isSelected ? Colors.white : const Color(0xFF52606D),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                );
              },
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemCount: _savingsTabs.length,
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _buildSavingsContent(selectedTabLabel),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSavingsContent(String selectedTabLabel) {
    if (_isLoadingOffers) {
      return const Center(
        key: ValueKey('offers-loading'),
        child: CircularProgressIndicator(),
      );
    }

    if (_offersError != null) {
      return Center(
        key: ValueKey('offers-error'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Unable to load. Tap to retry',
              style: TextStyle(
                color: Color(0xFF52606D),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => _fetchSavingsOffers(selectedTabLabel),
              child: const Text(
                'Retry',
                style: TextStyle(
                  color: _primaryBlue,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (_offers.isEmpty) {
      return const Center(
        key: ValueKey('offers-empty'),
        child: Text(
          'No offers available right now.',
          style: TextStyle(
            color: Color(0xFF52606D),
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    return ListView.separated(
      key: ValueKey('offers-list-$selectedTabLabel'),
      padding: const EdgeInsets.all(16),
      itemCount: _offers.length,
      itemBuilder: (context, index) {
        return _VerticalSavingsOfferCard(
          offer: _offers[index],
          onTap: _showOfferSnackBar,
        );
      },
      separatorBuilder: (_, __) => const SizedBox(height: 12),
    );
  }
}

class _VerticalSavingsOfferCard extends StatelessWidget {
  const _VerticalSavingsOfferCard({
    required this.offer,
    required this.onTap,
  });

  final OfferModel offer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 2,
      shadowColor: const Color(0x22000000),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: SizedBox(
          height: 120,
          width: double.infinity,
          child: Row(
            children: [
              SizedBox(
                width: 120,
                height: double.infinity,
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    bottomLeft: Radius.circular(12),
                  ),
                  child: Image(
                    image: NetworkImage(offer.imageUrl),
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const ColoredBox(
                        color: Color(0xFFE5E7EB),
                        child: Icon(Icons.image_not_supported_outlined),
                      );
                    },
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 10, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          "T&C'S APPLY",
                          style: TextStyle(
                            color: Color(0xFF6B7280),
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        offer.title,
                        style: const TextStyle(
                          color: Color(0xFF111827),
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          height: 1.05,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      const Divider(height: 1, color: Color(0xFFE5E7EB)),
                      const SizedBox(height: 3),
                      Text(
                        offer.subtitle,
                        style: const TextStyle(
                          color: Color(0xFF6B7280),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          height: 1.05,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Spacer(),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: onTap,
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFF1565C0),
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(78, 18),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            offer.buttonText,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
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
