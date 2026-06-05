import 'package:flutter/material.dart';

class HangatColors {
  HangatColors._();

  // Brand
  static const primary     = Color(0xFFEA580C);
  static const primaryDark = Color(0xFFC2410C);
  static const primarySoft = Color(0xFFFFEDD5);
  static const accent      = Color(0xFFF59E0B);

  // Semantic
  static const success = Color(0xFF16A34A);
  static const warning = Color(0xFFF59E0B);
  static const danger  = Color(0xFFDC2626);
  static const info    = Color(0xFF0EA5E9);

  // Surface
  static const background = Color(0xFFFFF7ED);
  static const surface    = Color(0xFFFFFFFF);
  static const surfaceAlt = Color(0xFFFAFAF9);

  // Text
  static const text      = Color(0xFF1C1917);
  static const textMuted = Color(0xFF78716C);
  static const border    = Color(0xFFE7E5E4);

  // Order status colors
  static Color statusColor(String status) => switch (status) {
    'PENDING'    => textMuted,
    'CONFIRMED'  => info,
    'PREPARING'  => warning,
    'PICKED_UP'  => info,
    'DELIVERED'  => success,
    'CANCELLED'  => danger,
    _            => textMuted,
  };

  static Color statusBgColor(String status) => switch (status) {
    'PENDING'    => const Color(0xFFF1F5F9),
    'CONFIRMED'  => const Color(0xFFE0F2FE),
    'PREPARING'  => const Color(0xFFFEF3C7),
    'PICKED_UP'  => const Color(0xFFE0F2FE),
    'DELIVERED'  => const Color(0xFFDCFCE7),
    'CANCELLED'  => const Color(0xFFFEE2E2),
    _            => const Color(0xFFF1F5F9),
  };
}
