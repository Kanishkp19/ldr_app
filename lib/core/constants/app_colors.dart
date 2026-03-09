import 'package:flutter/material.dart';

abstract final class AppColors {
  // Primary palette
  static const Color primary       = Color(0xFFE8A0BF);
  static const Color primaryDark   = Color(0xFFD4607A);
  static const Color primaryLight  = Color(0xFFF2C4D8);
  static const Color primaryXLight = Color(0xFFFDE8F0);

  // Background
  static const Color bgGradientTop    = Color(0xFFF8D7E8);
  static const Color bgGradientBottom = Color(0xFFFDF0F5);
  static const Color bgCard           = Color(0xFFFFFFFF);
  static const Color bgInput          = Color(0xFFFAF0F5);

  // Text
  static const Color textPrimary   = Color(0xFF2D1B2E);
  static const Color textSecondary = Color(0xFF8B6A7A);
  static const Color textMuted     = Color(0xFFB89AAA);
  static const Color textLink      = Color(0xFFD4607A);

  // Semantic
  static const Color success      = Color(0xFF7BBF9B);
  static const Color successLight = Color(0xFFE8F5EE);
  static const Color error        = Color(0xFFE05A5A);
  static const Color errorLight   = Color(0xFFFDE8E8);

  // Chat bubbles
  static const Color bubbleSelf        = Color(0xFFE8A0BF);
  static const Color bubblePartner     = Color(0xFFFFFFFF);
  static const Color bubbleSelfText    = Color(0xFFFFFFFF);
  static const Color bubblePartnerText = Color(0xFF2D1B2E);

  // Accent
  static const Color accent     = Color(0xFFD4607A);
  static const Color accentSoft = Color(0xFFF5D0DA);

  // Divider / border
  static const Color divider = Color(0xFFF0E0E8);
  static const Color border  = Color(0xFFEDD5E0);

  // Gradients
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [bgGradientTop, bgGradientBottom],
  );

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryDark],
  );

  // Shadows
  static List<BoxShadow> cardShadow = [
    BoxShadow(
      color: primary.withOpacity(0.18),
      blurRadius: 20,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> softShadow = [
    BoxShadow(
      color: primary.withOpacity(0.10),
      blurRadius: 12,
      offset: const Offset(0, 2),
    ),
  ];
}
