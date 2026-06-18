// ============================================================
//  hotel_card_widget.dart
//  Compact hotel result card
// ============================================================

import 'package:cognexiai_safar/features/hotel/theme/hotel_app_theme.dart';
import 'package:cognexiai_safar/features/hotel/widgets/hotel_circle_icon.dart';
import 'package:flutter/material.dart';

class HotelCardWidget extends StatelessWidget {
  final String image;
  final String name;
  final String location;
  final double rating;
  final double price;
  final int? discountPercent;
  final double? originalPrice;
  final VoidCallback? onTap;
  final bool absorbOfferTaps;

  const HotelCardWidget({
    super.key,
    required this.image,
    required this.name,
    required this.location,
    required this.rating,
    required this.price,
    this.discountPercent,
    this.originalPrice,
    this.onTap,
    this.absorbOfferTaps = false,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 380;
        final imageSize = isNarrow ? 96.0 : 116.0;
        final hasOffer = discountPercent != null &&
            discountPercent! > 0 &&
            originalPrice != null &&
            originalPrice! > price;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: AppColors.iconColor.withValues(alpha: 0.13),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(18),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(18),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _HotelImage(
                      image: image,
                      size: imageSize,
                      discountPercent: hasOffer ? discountPercent : null,
                      absorbOfferTaps: absorbOfferTaps,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      name,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: AppColors.textPrimary,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w900,
                                        height: 1.2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (!isNarrow) ...[
                                const SizedBox(width: 8),
                                _RatingBadge(rating: rating),
                              ],
                            ],
                          ),
                          if (isNarrow) ...[
                            const SizedBox(height: 6),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: _RatingBadge(rating: rating),
                            ),
                          ],
                          const SizedBox(height: 7),
                          Row(
                            children: [
                              Icon(
                                Icons.location_on_outlined,
                                size: 15,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  location,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(
                                child: hasOffer
                                    ? _OfferTapShield(
                                        enabled: absorbOfferTaps,
                                        child: _DiscountPriceBlock(
                                          originalPrice: originalPrice!,
                                          discountedPrice: price,
                                        ),
                                      )
                                    : _PriceBlock(price: price),
                              ),
                              if (onTap != null) ...[
                                const SizedBox(width: 12),
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  color: AppColors.iconColor,
                                  size: 26,
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _HotelImage extends StatelessWidget {
  final String image;
  final double size;
  final int? discountPercent;
  final bool absorbOfferTaps;

  const _HotelImage({
    required this.image,
    required this.size,
    this.discountPercent,
    this.absorbOfferTaps = false,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          fit: StackFit.expand,
          children: [
            _ResponsiveHotelImage(image: image, size: size),
            if (discountPercent != null)
              Positioned(
                left: 0,
                top: 10,
                child: _OfferTapShield(
                  enabled: absorbOfferTaps,
                  child: _OfferRibbon(discountPercent: discountPercent!),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _OfferTapShield extends StatelessWidget {
  final bool enabled;
  final Widget child;

  const _OfferTapShield({
    required this.enabled,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {},
      child: child,
    );
  }
}

class _OfferRibbon extends StatelessWidget {
  final int discountPercent;

  const _OfferRibbon({required this.discountPercent});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(9, 5, 11, 5),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF8E24AA), Color(0xFFB04BD0)],
        ),
        borderRadius: const BorderRadius.horizontal(
          right: Radius.circular(10),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.iconColor.withValues(alpha: 0.22),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Text(
        '$discountPercent% OFF',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: AppColors.textLight,
          fontSize: 11,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _ResponsiveHotelImage extends StatelessWidget {
  final String image;
  final double size;

  const _ResponsiveHotelImage({required this.image, required this.size});

  @override
  Widget build(BuildContext context) {
    if (image.startsWith('http')) {
      return Image.network(
        image,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _ImageFallback(size: size),
      );
    }

    return Image.asset(
      image,
      width: size,
      height: size,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _ImageFallback(size: size),
    );
  }
}

class _ImageFallback extends StatelessWidget {
  final double size;

  const _ImageFallback({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      color: AppColors.background,
      child: const Center(
        child: HotelCircleIcon(icon: Icons.hotel, size: 44, iconSize: 22),
      ),
    );
  }
}

class _PriceBlock extends StatelessWidget {
  final double price;

  const _PriceBlock({required this.price});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '\u20B9${price.toStringAsFixed(0)}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 19,
            fontWeight: FontWeight.w900,
          ),
        ),
        Text(
          'per night',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _DiscountPriceBlock extends StatelessWidget {
  final double originalPrice;
  final double discountedPrice;

  const _DiscountPriceBlock({
    required this.originalPrice,
    required this.discountedPrice,
  });

  @override
  Widget build(BuildContext context) {
    final savings = originalPrice - discountedPrice;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.end,
          spacing: 7,
          runSpacing: 2,
          children: [
            Text(
              '\u20B9${discountedPrice.toStringAsFixed(0)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              '\u20B9${originalPrice.toStringAsFixed(0)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                decoration: TextDecoration.lineThrough,
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Text(
          'Save \u20B9${savings.toStringAsFixed(0)} per night',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.success,
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _RatingBadge extends StatelessWidget {
  final double rating;

  const _RatingBadge({required this.rating});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 241, 219, 20),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            rating.toStringAsFixed(1),
            style: const TextStyle(
              color: AppColors.textLight,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(width: 2),
          HotelCircleIcon(
            icon: Icons.star,
            size: 18,
            iconSize: 9,
            padding: EdgeInsets.all(4),
            iconColor: Colors.yellow,
          ),
        ],
      ),
    );
  }
}
