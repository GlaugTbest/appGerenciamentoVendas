import 'package:flutter/material.dart';

abstract class AppColors {
  // Brand — rosa/marrom de brigadeiro
  static const Color primary = Color(0xFFB5446E);
  static const Color primaryLight = Color(0xFFD4748F);
  static const Color primaryDark = Color(0xFF8B2A4E);

  static const Color secondary = Color(0xFF6B3A2A);
  static const Color secondaryLight = Color(0xFF8B5A4A);
  static const Color accent = Color(0xFFFF8FA3);

  // Neutros
  static const Color background = Color(0xFFF8F4F2);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF3EBE8);

  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF6B6B6B);
  static const Color textHint = Color(0xFFAAAAAA);

  static const Color divider = Color(0xFFEEEEEE);
  static const Color border = Color(0xFFDDDDDD);

  // Semânticas
  static const Color success = Color(0xFF2E7D32);
  static const Color successLight = Color(0xFFE8F5E9);
  static const Color warning = Color(0xFFF57C00);
  static const Color warningLight = Color(0xFFFFF3E0);
  static const Color error = Color(0xFFC62828);
  static const Color errorLight = Color(0xFFFFEBEE);
  static const Color info = Color(0xFF1565C0);
  static const Color infoLight = Color(0xFFE3F2FD);

  // Dark mode
  static const Color backgroundDark = Color(0xFF121212);
  static const Color surfaceDark = Color(0xFF1E1E1E);
  static const Color surfaceVariantDark = Color(0xFF2C2C2C);
  static const Color textPrimaryDark = Color(0xFFF5F5F5);
  static const Color textSecondaryDark = Color(0xFFAAAAAA);

  // Cards específicos do dashboard
  static const Color cardSales = Color(0xFFB5446E);
  static const Color cardProfit = Color(0xFF2E7D32);
  static const Color cardExpenses = Color(0xFFF57C00);
  static const Color cardAverage = Color(0xFF1565C0);
}
