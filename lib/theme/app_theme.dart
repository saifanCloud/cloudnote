import 'package:flutter/material.dart';

class AppTheme {
  static const Color background = Color(0xFFF7F8FA);
  static const Color surface = Colors.white;
  static const Color primary = Color(0xFF1A1A1A);
  static const Color textPrimary = Color(0xFF111111);
  static const Color textSecondary = Color(0xFF555555);
  static const Color textTertiary = Color(0xFF999999);
  
  static const Color success = Color(0xFF27AE60);
  static const Color warning = Color(0xFFF2994A);
  static const Color danger = Color(0xFFEB5757);
  static const Color info = Color(0xFF2F80ED);
  static const Color purple = Color(0xFF9B51E0);
  
  static const double radiusXS = 8.0;
  static const double radiusSM = 12.0;
  static const double radiusMD = 16.0;
  static const double radiusLG = 24.0;
  
  static List<BoxShadow> get softShadow => [
        BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 12, offset: const Offset(0, 4)),
        BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 4, offset: const Offset(0, 1)),
      ];
  
  static List<BoxShadow> get elevatedShadow => [
        BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 20, offset: const Offset(0, 8)),
        BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: const Offset(0, 2)),
      ];
  
  static InputDecoration inputDecoration({String? hintText}) => InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(color: textTertiary, fontSize: 15),
        border: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      );
}