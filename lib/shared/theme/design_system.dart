import 'package:flutter/material.dart';

class DS {
  // 🎨 COLORS (your app style)
  static const primary = Color(0xFF4A80F0); // soft blue
  static const bg = Color(0xFFF4F7FF); // light blue background
  static const card = Colors.white;

  static const textPrimary = Color(0xFF1E293B);
  static const textSecondary = Color(0xFF94A3B8);

  static const success = Color(0xFF22C55E);
  static const danger = Color(0xFFEF4444);
  static const border = Color(0xFFE2E8F0);

  // 📏 SPACING
  static const padding = 16.0;
  static const radius = 16.0;

  // 🧱 CARD
  static BoxDecoration cardStyle = BoxDecoration(
    color: card,
    borderRadius: BorderRadius.circular(radius),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.04),
        blurRadius: 10,
        offset: const Offset(0, 4),
      ),
    ],
  );

  // 🔘 BUTTON
  static ButtonStyle primaryButton = ElevatedButton.styleFrom(
    backgroundColor: primary,
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    padding: const EdgeInsets.symmetric(vertical: 14),
  );

  // 📝 TEXT
  static const title = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: textPrimary,
  );

  static const subtitle = TextStyle(fontSize: 14, color: textSecondary);

  static const price = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: primary,
  );
}
