import 'package:flutter/material.dart';

/// Centralized Design System Tokens for DONKEY
/// "Tiny friends. Big reminders."
class AppColors {
  // Primary & Backgrounds
  static const Color donkeyBlue = Color(0xFF6FA8E8);
  static const Color donkeyBlueLight = Color(0xFFEAF4FF);
  static const Color donkeyBlueDark = Color(0xFF4F8FD8);
  static const Color donkeyBlueGlow = Color(0x336FA8E8);

  static const Color warmCream = Color(0xFFFAF6F0);
  static const Color ivorySurface = Color(0xFFFFFDF9);
  static const Color cardSurface = Color(0xFFFFFFFF);
  static const Color darkAlertSurface = Color(0xFF263238);

  // Dark Theme Palette
  static const Color darkBg = Color(0xFF1E1B18);
  static const Color darkSurface = Color(0xFF282420);
  static const Color darkCard = Color(0xFF332E29);
  static const Color darkBorder = Color(0xFF453E38);
  static const Color darkTextPrimary = Color(0xFFFBF8F4);
  static const Color darkTextSecondary = Color(0xFFD4C8BE);
  static const Color darkTextMuted = Color(0xFFA69A90);

  // Text Colors (warm charcoal/brown hierarchy)
  static const Color textDark = Color(0xFF3E2723);
  static const Color warmBrown = Color(0xFF5D3A1A);
  static const Color warmBrownLight = Color(0xFF795548);
  static const Color warmBrownSubtle = Color(0xFFA89F91);
  static const Color borderSoft = Color(0xFFEDE0D4);
  static const Color borderSubtle = Color(0xFFF4EFEA);

  // Companion Accents
  // Mimi (Cat) - Playful Pink
  static const Color mimiPink = Color(0xFFE89BA7);
  static const Color mimiPinkLight = Color(0xFFFFF0F3);
  static const Color mimiPinkDark = Color(0xFFC76D7B);

  // Mochi (Teddy) - Warm Amber/Brown
  static const Color mochiAmber = Color(0xFFC99765);
  static const Color mochiOrange = Color(0xFFE59866);
  static const Color mochiLight = Color(0xFFFAF2EA);

  // Bunny (Rabbit) - Soft Mint / Pastel Blue
  static const Color bunnyMint = Color(0xFF52BE80);
  static const Color bunnyBlue = Color(0xFF9DC4E8);
  static const Color bunnyLight = Color(0xFFEBF8F2);

  // Panda (Panda) - Lavender & Calm Slate
  static const Color pandaLavender = Color(0xFF9B59B6);
  static const Color pandaSlate = Color(0xFF6C7A89);
  static const Color pandaLight = Color(0xFFF4F0FB);

  // Puppy (Dog) - Energetic Golden Orange
  static const Color puppyGold = Color(0xFFF39C12);
  static const Color puppyOrange = Color(0xFFE59866);
  static const Color puppyLight = Color(0xFFFDF6EE);

  // Donkey (Faithful Friend) - Sky Blue & Warm Gold
  static const Color donkeyPrimary = Color(0xFF6FA8E8);
  static const Color donkeyLight = Color(0xFFEAF4FF);
  static const Color donkeyAccent = Color(0xFFF9BF3B);

  // Functional Status Colors
  static const Color success = Color(0xFF4CAF50);
  static const Color successLight = Color(0xFFEDFBF2);
  static const Color warning = Color(0xFFFFA726);
  static const Color warningLight = Color(0xFFFEF9E7);
  static const Color danger = Color(0xFFE57373);
  static const Color dangerLight = Color(0xFFFDEDEC);

  // Legacy Aliases
  static const Color textMuted = Color(0xFF795548);
  static const Color pastelBlue = Color(0xFFEAF4FF);
  static const Color statusCompleted = Color(0xFF4CAF50);
  static const Color softBorder = Color(0xFFEDE0D4);
}

class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 40.0;
}

class AppRadius {
  static const double r12 = 12.0;
  static const double r16 = 16.0;
  static const double r20 = 20.0;
  static const double r24 = 24.0;
  static const double r28 = 28.0;
  static const double r32 = 32.0;
  static const double pill = 100.0;
}

class AppShadows {
  static const List<BoxShadow> soft = [
    BoxShadow(
      color: Color(0x0A4A3728),
      blurRadius: 10,
      offset: Offset(0, 4),
      spreadRadius: 0,
    ),
  ];

  static const List<BoxShadow> floating = [
    BoxShadow(
      color: Color(0x124A3728),
      blurRadius: 18,
      offset: Offset(0, 6),
      spreadRadius: 1,
    ),
  ];
}

class AppAnimations {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 500);

  static const Curve defaultCurve = Curves.easeInOutCubic;
  static const Curve bouncy = Curves.elasticOut;
}
