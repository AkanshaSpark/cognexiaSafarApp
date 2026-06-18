import 'package:flutter/material.dart';

class PromoCarouselWidget extends StatelessWidget {
  const PromoCarouselWidget({
    super.key,
    required this.pageController,
    required this.onPageChanged,
    required this.currentIndex,
  });

  final PageController pageController;
  final ValueChanged<int> onPageChanged;
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    final slides = [
      _PromoSlide(
        gradient: const [Color(0xFF1E66C3), Color(0xFF3949AB)],
        headline: 'Up to 40% OFF',
        subtitle: 'On Flights, Hotels & Bus Booking',
        imageUrl:
            'https://images.unsplash.com/photo-1436491865332-7a61a109cc05?auto=format&fit=crop&w=420&q=80',
      ),
      _PromoSlide(
        gradient: const [Color(0xFF004D40), Color(0xFF00796B)],
        headline: 'Save Big on Stays',
        subtitle: 'Exclusive hotel deals across top destinations',
        imageUrl:
            'https://images.unsplash.com/photo-1566073771259-6a8506099945?auto=format&fit=crop&w=420&q=80',
      ),
      _PromoSlide(
        gradient: const [Color(0xFFF57C00), Color(0xFFFF9800)],
        headline: 'Best Bus Fares',
        subtitle: 'Comfort rides at pocket-friendly prices',
        imageUrl:
            'https://images.unsplash.com/photo-1570125909232-eb263c188f7e?auto=format&fit=crop&w=420&q=80',
      ),
    ];

    return Column(
      children: [
        SizedBox(
          height: 176,
          child: PageView.builder(
            controller: pageController,
            onPageChanged: onPageChanged,
            itemCount: slides.length,
            itemBuilder: (context, index) {
              final slide = slides[index];
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: slide.gradient),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFD54F),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: const Text(
                              'SPECIAL OFFER',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 10,
                                color: Color(0xFF5D4037),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            slide.headline,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 22,
                              height: 1.05,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            slide.subtitle,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton(
                            onPressed: () {},
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.white),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            child: const Text('Book Now ->'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 90,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(slide.imageUrl, fit: BoxFit.cover),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(slides.length, (index) {
            final isActive = currentIndex == index;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: isActive ? 18 : 10,
              height: 10,
              decoration: BoxDecoration(
                color: isActive ? const Color(0xFF1565C0) : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isActive ? const Color(0xFF1565C0) : Colors.grey,
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _PromoSlide {
  const _PromoSlide({
    required this.gradient,
    required this.headline,
    required this.subtitle,
    required this.imageUrl,
  });

  final List<Color> gradient;
  final String headline;
  final String subtitle;
  final String imageUrl;
}
