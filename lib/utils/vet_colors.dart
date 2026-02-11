import 'package:flutter/material.dart';

/// Centralized color system for the Digitail veterinary app
/// All colors are vet-safe and pet-friendly
class VetColors {
  // ============================================
  // 🎯 Primary Brand Colors
  // ============================================
  static const Color softBlue = Color(0xFF6EC1E4);
  static const Color teal = Color(0xFF2FA4A9);
  static const Color mintGreen = Color(0xFF6FCF97);

  // ============================================
  // 🐶 Dog-Friendly Colors (Blue / Yellow spectrum)
  // ============================================
  static const Color navyBlue = Color(0xFF1F3C88);
  static const Color goldenYellow = Color(0xFFF2C94C);
  static const Color beige = Color(0xFFF5F1E8);

  // ============================================
  // 🐱 Cat-Friendly Colors (Soft & Calm)
  // ============================================
  static const Color lavender = Color(0xFFB39DDB);
  static const Color dustyRose = Color(0xFFD9A5B3);
  static const Color mauve = Color(0xFF9C6B8F);

  // ============================================
  // 🚦 Status Colors (don't freestyle here)
  // ============================================
  static const Color successGreen = Color(0xFF27AE60);
  static const Color warningAmber = Color(0xFFF2994A);
  static const Color errorRed = Color(0xFFEB5757);
  static const Color infoBlue = Color(0xFF2D9CDB);

  // ============================================
  // 🧊 Neutral UI Colors
  // ============================================
  static const Color offWhite = Color(0xFFFAFAFA);
  static const Color warmGray = Color(0xFF9E9E9E);
  static const Color charcoal = Color(0xFF333333);

  // ============================================
  // 🎨 Color Mapping (Key -> Color)
  // ============================================
  static Color? getColorByKey(String key) {
    switch (key.toLowerCase()) {
      // Brand
      case 'softblue':
      case 'soft_blue':
        return softBlue;
      case 'teal':
        return teal;
      case 'mintgreen':
      case 'mint_green':
        return mintGreen;

      // Dog
      case 'navyblue':
      case 'navy_blue':
        return navyBlue;
      case 'goldenyellow':
      case 'golden_yellow':
        return goldenYellow;
      case 'beige':
        return beige;

      // Cat
      case 'lavender':
        return lavender;
      case 'dustyrose':
      case 'dusty_rose':
        return dustyRose;
      case 'mauve':
        return mauve;

      // Status
      case 'successgreen':
      case 'success_green':
        return successGreen;
      case 'warningamber':
      case 'warning_amber':
        return warningAmber;
      case 'errorred':
      case 'error_red':
        return errorRed;
      case 'infoblue':
      case 'info_blue':
        return infoBlue;

      // Neutral
      case 'offwhite':
      case 'off_white':
        return offWhite;
      case 'warmgray':
      case 'warm_gray':
        return warmGray;
      case 'charcoal':
        return charcoal;

      default:
        return null;
    }
  }

  // ============================================
  // 🎨 Color Shades Generator
  // ============================================
  static List<Color> getColorShades(Color baseColor) {
    return [
      _lighten(baseColor, 0.4), // Light
      _lighten(baseColor, 0.2), // Light Medium
      baseColor, // Base
      _darken(baseColor, 0.2), // Dark Medium
      _darken(baseColor, 0.4), // Dark
    ];
  }

  static Color _lighten(Color color, double amount) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(color);
    final lightness = (hsl.lightness + amount).clamp(0.0, 1.0);
    return hsl.withLightness(lightness).toColor();
  }

  static Color _darken(Color color, double amount) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(color);
    final lightness = (hsl.lightness - amount).clamp(0.0, 1.0);
    return hsl.withLightness(lightness).toColor();
  }
}

/// Color option model for dropdowns
class ColorOption {
  final String key;
  final String displayName;
  final Color color;
  final List<Color> shades;

  const ColorOption({
    required this.key,
    required this.displayName,
    required this.color,
    required this.shades,
  });
}

/// Predefined color options with shades for pet colors
class VetColorOptions {
  static final List<ColorOption> allColors = [
    // Brand Colors
    ColorOption(
      key: 'softBlue',
      displayName: 'Soft Blue',
      color: VetColors.softBlue,
      shades: VetColors.getColorShades(VetColors.softBlue),
    ),
    ColorOption(
      key: 'teal',
      displayName: 'Teal',
      color: VetColors.teal,
      shades: VetColors.getColorShades(VetColors.teal),
    ),
    ColorOption(
      key: 'mintGreen',
      displayName: 'Mint Green',
      color: VetColors.mintGreen,
      shades: VetColors.getColorShades(VetColors.mintGreen),
    ),

    // Dog-Friendly Colors
    ColorOption(
      key: 'navyBlue',
      displayName: 'Navy Blue',
      color: VetColors.navyBlue,
      shades: VetColors.getColorShades(VetColors.navyBlue),
    ),
    ColorOption(
      key: 'goldenYellow',
      displayName: 'Golden Yellow',
      color: VetColors.goldenYellow,
      shades: VetColors.getColorShades(VetColors.goldenYellow),
    ),
    ColorOption(
      key: 'beige',
      displayName: 'Beige',
      color: VetColors.beige,
      shades: VetColors.getColorShades(VetColors.beige),
    ),

    // Cat-Friendly Colors
    ColorOption(
      key: 'lavender',
      displayName: 'Lavender',
      color: VetColors.lavender,
      shades: VetColors.getColorShades(VetColors.lavender),
    ),
    ColorOption(
      key: 'dustyRose',
      displayName: 'Dusty Rose',
      color: VetColors.dustyRose,
      shades: VetColors.getColorShades(VetColors.dustyRose),
    ),
    ColorOption(
      key: 'mauve',
      displayName: 'Mauve',
      color: VetColors.mauve,
      shades: VetColors.getColorShades(VetColors.mauve),
    ),

    // Status Colors
    ColorOption(
      key: 'successGreen',
      displayName: 'Success Green',
      color: VetColors.successGreen,
      shades: VetColors.getColorShades(VetColors.successGreen),
    ),
    ColorOption(
      key: 'warningAmber',
      displayName: 'Warning Amber',
      color: VetColors.warningAmber,
      shades: VetColors.getColorShades(VetColors.warningAmber),
    ),
    ColorOption(
      key: 'errorRed',
      displayName: 'Error Red',
      color: VetColors.errorRed,
      shades: VetColors.getColorShades(VetColors.errorRed),
    ),
    ColorOption(
      key: 'infoBlue',
      displayName: 'Info Blue',
      color: VetColors.infoBlue,
      shades: VetColors.getColorShades(VetColors.infoBlue),
    ),

    // Neutral Colors
    ColorOption(
      key: 'offWhite',
      displayName: 'Off White',
      color: VetColors.offWhite,
      shades: VetColors.getColorShades(VetColors.offWhite),
    ),
    ColorOption(
      key: 'warmGray',
      displayName: 'Warm Gray',
      color: VetColors.warmGray,
      shades: VetColors.getColorShades(VetColors.warmGray),
    ),
    ColorOption(
      key: 'charcoal',
      displayName: 'Charcoal',
      color: VetColors.charcoal,
      shades: VetColors.getColorShades(VetColors.charcoal),
    ),

    // Traditional Pet Colors
    ColorOption(
      key: 'black',
      displayName: 'Black',
      color: Colors.black,
      shades: VetColors.getColorShades(Colors.black),
    ),
    ColorOption(
      key: 'white',
      displayName: 'White',
      color: Colors.white,
      shades: VetColors.getColorShades(Colors.white),
    ),
    ColorOption(
      key: 'brown',
      displayName: 'Brown',
      color: const Color(0xFF8B4513),
      shades: VetColors.getColorShades(const Color(0xFF8B4513)),
    ),
    ColorOption(
      key: 'tan',
      displayName: 'Tan',
      color: const Color(0xFFD2B48C),
      shades: VetColors.getColorShades(const Color(0xFFD2B48C)),
    ),
    ColorOption(
      key: 'cream',
      displayName: 'Cream',
      color: const Color(0xFFFFFDD0),
      shades: VetColors.getColorShades(const Color(0xFFFFFDD0)),
    ),
    ColorOption(
      key: 'gray',
      displayName: 'Gray',
      color: Colors.grey,
      shades: VetColors.getColorShades(Colors.grey),
    ),
    ColorOption(
      key: 'silver',
      displayName: 'Silver',
      color: const Color(0xFFC0C0C0),
      shades: VetColors.getColorShades(const Color(0xFFC0C0C0)),
    ),
    ColorOption(
      key: 'red',
      displayName: 'Red',
      color: Colors.red,
      shades: VetColors.getColorShades(Colors.red),
    ),
    ColorOption(
      key: 'orange',
      displayName: 'Orange',
      color: Colors.orange,
      shades: VetColors.getColorShades(Colors.orange),
    ),
    ColorOption(
      key: 'yellow',
      displayName: 'Yellow',
      color: Colors.yellow,
      shades: VetColors.getColorShades(Colors.yellow),
    ),
    ColorOption(
      key: 'fawn',
      displayName: 'Fawn',
      color: const Color(0xFFE5AA70),
      shades: VetColors.getColorShades(const Color(0xFFE5AA70)),
    ),
  ];

  /// Get display names for dropdown
  static List<String> get displayNames => allColors.map((c) => c.displayName).toList();

  /// Get color option by key
  static ColorOption? getByKey(String key) {
    try {
      return allColors.firstWhere((c) => c.key.toLowerCase() == key.toLowerCase());
    } catch (e) {
      return null;
    }
  }

  /// Get color option by display name
  static ColorOption? getByDisplayName(String displayName) {
    try {
      return allColors.firstWhere((c) => c.displayName == displayName);
    } catch (e) {
      return null;
    }
  }
}
