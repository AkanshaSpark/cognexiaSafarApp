import 'package:flutter/material.dart';

class PromoBanner extends StatelessWidget {
  const PromoBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.asset(
          'assets/images/train.jpg',
          width: double.infinity,
          height: 150,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}

// Ruchira: This is a simple promo banner widget that displays a static image. You can replace the image with any promotional content you want to show to users, such as offers, discounts, or new features related to train bookings. The banner is designed to be visually appealing and can be easily integrated into the train search screen or any other relevant section of the app.  