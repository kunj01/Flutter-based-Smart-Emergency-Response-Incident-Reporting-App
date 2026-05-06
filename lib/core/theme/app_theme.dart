import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Color Palette
  static const Color background = Color(0xFF0A0E1A);
  static const Color surface = Color(0xFF111827);
  static const Color card = Color(0xFF1C2333);
  static const Color primaryAccent = Color(0xFF3B82F6);
  static const Color critical = Color(0xFFEF4444);
  static const Color high = Color(0xFFF97316);
  static const Color medium = Color(0xFFEAB308);
  static const Color low = Color(0xFF22C55E);
  static const Color textPrimary = Color(0xFFF9FAFB);
  static const Color textSecondary = Color(0xFF9CA3AF);

  // Priority Colors
  static Color priorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'critical':
        return critical;
      case 'high':
        return high;
      case 'medium':
        return medium;
      case 'low':
        return low;
      default:
        return textSecondary;
    }
  }

  // Status Colors
  static Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'reported':
        return primaryAccent;
      case 'in progress':
        return high;
      case 'resolved':
        return low;
      default:
        return textSecondary;
    }
  }

  // Category Icons
  static IconData categoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'medical':
        return Icons.local_hospital_rounded;
      case 'fire':
        return Icons.local_fire_department_rounded;
      case 'security':
        return Icons.security_rounded;
      case 'natural disaster':
        return Icons.cyclone_rounded;
      default:
        return Icons.warning_amber_rounded;
    }
  }

  // Priority Icons
  static IconData priorityIcon(String priority) {
    switch (priority.toLowerCase()) {
      case 'critical':
        return Icons.local_fire_department_rounded;
      case 'high':
        return Icons.priority_high_rounded;
      case 'medium':
        return Icons.remove_rounded;
      case 'low':
        return Icons.arrow_downward_rounded;
      default:
        return Icons.help_outline_rounded;
    }
  }

  // Typography Styles
  static TextStyle get headingStyle => GoogleFonts.inter(
        fontWeight: FontWeight.w800,
        color: textPrimary,
        fontSize: 24,
      );

  static TextStyle get titleStyle => GoogleFonts.inter(
        fontWeight: FontWeight.w700,
        color: textPrimary,
        fontSize: 18,
      );

  static TextStyle get subtitleStyle => GoogleFonts.inter(
        fontWeight: FontWeight.w500,
        color: textSecondary,
        fontSize: 14,
      );

  static TextStyle get bodyStyle => GoogleFonts.inter(
        fontWeight: FontWeight.w400,
        color: textPrimary,
        fontSize: 14,
      );

  static TextStyle get captionStyle => GoogleFonts.inter(
        fontWeight: FontWeight.w400,
        color: textSecondary,
        fontSize: 12,
      );

  static TextStyle get labelStyle => GoogleFonts.inter(
        fontWeight: FontWeight.w600,
        color: textPrimary,
        fontSize: 12,
      );

  // Card Decoration
  static BoxDecoration get cardDecoration => BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      );

  static BoxDecoration glassDecoration({Color? borderColor}) => BoxDecoration(
        color: card.withOpacity(0.85),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: borderColor ?? Colors.white.withOpacity(0.1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      );

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      primaryColor: primaryAccent,
      colorScheme: const ColorScheme.dark(
        primary: primaryAccent,
        secondary: Color(0xFF6366F1),
        surface: surface,
        background: background,
        error: critical,
      ),
      textTheme: GoogleFonts.interTextTheme(
        const TextTheme(
          bodyLarge: TextStyle(color: textPrimary),
          bodyMedium: TextStyle(color: textPrimary),
          bodySmall: TextStyle(color: textSecondary),
          titleLarge: TextStyle(
              color: textPrimary, fontWeight: FontWeight.w700),
          titleMedium: TextStyle(
              color: textPrimary, fontWeight: FontWeight.w600),
          titleSmall: TextStyle(
              color: textPrimary, fontWeight: FontWeight.w600),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        elevation: 0,
        iconTheme: const IconThemeData(color: textPrimary),
        titleTextStyle: GoogleFonts.inter(
          color: textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        centerTitle: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: primaryAccent, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: critical),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: critical, width: 1.5),
        ),
        labelStyle: GoogleFonts.inter(color: textSecondary, fontSize: 14),
        hintStyle: GoogleFonts.inter(color: textSecondary, fontSize: 14),
        errorStyle: GoogleFonts.inter(color: critical, fontSize: 12),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryAccent,
          foregroundColor: Colors.white,
          textStyle:
              GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surface,
        labelStyle: GoogleFonts.inter(color: textPrimary, fontSize: 13),
        side: BorderSide(color: Colors.white.withOpacity(0.15)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      dividerColor: Colors.white.withOpacity(0.06),
      useMaterial3: true,
    );
  }
}
