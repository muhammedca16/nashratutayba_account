import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary Brand: Deep Ledger Emerald Green + Crimson Red
  static const Color primary = Color(0xFF0B6E4F);
  static const Color primaryDark = Color(0xFF074B36);
  static const Color primaryLight = Color(0xFFE7F5EF);

  static const Color accentRed = Color(0xFFC81E2B);
  static const Color accentRedDark = Color(0xFF8C1420);
  static const Color accentRedLight = Color(0xFFFDECEE);

  // Neutral Obsidian bridge for smooth red-green gradients
  static const Color ledgerSlate = Color(0xFF172126);

  // Background & Surfaces
  static const Color background = Color(0xFFF5F6F8);
  static const Color surface = Colors.white;
  static const Color surfaceMuted = Color(0xFFF1F3F5);

  // Text
  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF64748B);

  // Accounting Status Colors
  static const Color success = Color(0xFF15803D);
  static const Color successLight = Color(0xFFDCFCE7);
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerLight = Color(0xFFFEE2E2);
  static const Color warning = Color(0xFFD97706);
  static const Color warningLight = Color(0xFFFEF3C7);

  // Neutral Borders & Dividers
  static const Color border = Color(0xFFE4E7EC);
  static const Color divider = Color(0xFFEEF0F4);

  // Card
  static const Color card = Colors.white;

  // Icon
  static const Color icon = Color(0xFF475569);

  // Signature Red-Green Combined Accounting Gradient
  static const LinearGradient ledgerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryDark, ledgerSlate, accentRedDark],
    stops: [0.0, 0.52, 1.0],
  );
}
