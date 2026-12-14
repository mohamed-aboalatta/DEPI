import 'package:flutter/material.dart';

/// Semantic colors used for nutrition categories, macros, and meal types.
abstract final class AppColors {
  static const primary = Color(0xFF10B981);
  static const primaryDark = Color(0xFF059669);
  static const primaryLight = Color(0xFF34D399);

  static const protein = Color(0xFF8B5CF6);
  static const carbs = Color(0xFF0EA5E9);
  static const fat = Color(0xFFF59E0B);
  static const calories = Color(0xFF10B981);
  static const fiber = Color(0xFF14B8A6);
  static const sugar = Color(0xFFEF4444);
  static const sodium = Color(0xFF6366F1);

  static const breakfast = Color(0xFFF59E0B);
  static const lunch = Color(0xFF10B981);
  static const dinner = Color(0xFF6366F1);
  static const snack = Color(0xFFEC4899);

  static const healthRed = Color(0xFFEF4444);
  static const healthAmber = Color(0xFFF59E0B);
  static const healthGreen = Color(0xFF10B981);

  static LinearGradient healthGradient = const LinearGradient(
    colors: [healthRed, healthAmber, healthGreen],
  );
}
