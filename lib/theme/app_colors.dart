import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Light, nature-led palette. Green is reserved for real status and actions.
  static const primary = Color(0xFF1F7A4D);
  static const primaryLight = Color(0xFF74C69D);
  static const primaryDark = Color(0xFF17633F);
  static const accent = Color(0xFF2EC486);
  static const ink = Color(0xFF183229);
  static const muted = Color(0xFF5F7168);
  static const canvas = Color(0xFFF6F8F6);
  static const surface = Color(0xFFFFFFFF);
  static const line = Color(0xFFE2EAE5);
  static const darkBg = canvas;
  static const darkSurface = surface;
}

Color dosisColor(String? tingkat) {
  switch (tingkat?.toUpperCase()) {
    case 'AMAN':
      return const Color(0xFF34D399);
    case 'PREVENTIF':
      return const Color(0xFFFBBF24);
    case 'WASPADA':
      return const Color(0xFFFB923C);
    case 'KRITIS':
      return const Color(0xFFF87171);
    default:
      return const Color(0xFF94A3B8);
  }
}

extension ColorAlpha on Color {
  /// Versi ringkas withOpacity (aman di semua versi Flutter).
  Color o(double opacity) => withAlpha((opacity * 255).round());
}
