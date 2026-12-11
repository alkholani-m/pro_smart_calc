import 'package:flutter/material.dart';

class AppThemePalette {
  final String nameAr;
  final String nameEn;
  final Color primary;
  final Color secondary;
  final Color accent;

  const AppThemePalette({
    required this.nameAr,
    required this.nameEn,
    required this.primary,
    required this.secondary,
    required this.accent,
  });
}

class AppColors {
  AppColors._();

  static const List<AppThemePalette> palettes = [
    AppThemePalette(
      nameAr: 'الزمردي الملكي',
      nameEn: 'Emerald Pro',
      primary: Color(0xFF10B981),
      secondary: Color(0xFF059669),
      accent: Color(0xFF34D399),
    ),
    AppThemePalette(
      nameAr: 'الذهبي الفاخر',
      nameEn: 'Royal Gold',
      primary: Color(0xFFEAB308),
      secondary: Color(0xFFCA8A04),
      accent: Color(0xFFFACC15),
    ),
    AppThemePalette(
      nameAr: 'الياقوتي الأزرق',
      nameEn: 'Sapphire Blue',
      primary: Color(0xFF3B82F6),
      secondary: Color(0xFF2563EB),
      accent: Color(0xFF60A5FA),
    ),
    AppThemePalette(
      nameAr: 'البنفسجي التقني',
      nameEn: 'Cyber Violet',
      primary: Color(0xFF8B5CF6),
      secondary: Color(0xFF7C3AED),
      accent: Color(0xFFA78BFA),
    ),
  ];

  // ألوان الوضع الليلي
  static const Color darkBackground = Color(0xFF0B0F17);
  static const Color darkSurface = Color(0xFF131A26);
  static const Color darkCard = Color(0xFF1A2333);
  static const Color darkButtonNumber = Color(0xFF1E293B);
  static const Color darkButtonOperator = Color(0xFF263449);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFF94A3B8);

  // ألوان الوضع النهاري
  static const Color lightBackground = Color(0xFFF1F5F9);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFE2E8F0);
  static const Color lightButtonNumber = Color(0xFFFFFFFF);
  static const Color lightButtonOperator = Color(0xFFE2E8F0);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF475569);

  static const Color danger = Color(0xFFEF4444);
}