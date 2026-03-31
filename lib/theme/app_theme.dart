import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Primary palette
  static const Color primary = Color(0xFF1B6CA8);
  static const Color primaryLight = Color(0xFF4A90D9);
  static const Color primaryContainer = Color(0xFFD6E8F7);
  static const Color secondary = Color(0xFF0F9D6E);
  static const Color secondaryContainer = Color(0xFFCCF0E4);

  // Semantic colors
  static const Color success = Color(0xFF0F9D6E);
  static const Color successContainer = Color(0xFFCCF0E4);
  static const Color warning = Color(0xFFE07B00);
  static const Color warningContainer = Color(0xFFFFF0D6);
  static const Color errorColor = Color(0xFFC62828);
  static const Color errorContainer = Color(0xFFFFDAD6);

  // Surface palette
  static const Color background = Color(0xFFF0F4F8);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF3F6FA);
  static const Color outline = Color(0xFFB0BEC5);
  static const Color muted = Color(0xFF8A9BB0);

  // Category colors
  static const Color catFood = Color(0xFFFF6B6B);
  static const Color catTransport = Color(0xFF4ECDC4);
  static const Color catShopping = Color(0xFFFFB300);
  static const Color catHealth = Color(0xFF43A047);
  static const Color catEntertainment = Color(0xFF7E57C2);
  static const Color catBills = Color(0xFFFF8F00);
  static const Color catOther = Color(0xFF78909C);

  static Map<String, Color> categoryColors = {
    'Food': catFood,
    'Transport': catTransport,
    'Shopping': catShopping,
    'Health': catHealth,
    'Entertainment': catEntertainment,
    'Bills': catBills,
    'Other': catOther,
  };

  static Map<String, IconData> categoryIcons = {
    'Food': Icons.restaurant_rounded,
    'Transport': Icons.directions_car_rounded,
    'Shopping': Icons.shopping_bag_rounded,
    'Health': Icons.favorite_rounded,
    'Entertainment': Icons.movie_rounded,
    'Bills': Icons.receipt_long_rounded,
    'Other': Icons.more_horiz_rounded,
  };

  static ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    colorScheme: const ColorScheme.light(
      primary: primary,
      primaryContainer: primaryContainer,
      secondary: secondary,
      secondaryContainer: secondaryContainer,
      surface: surface,
      error: errorColor,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: Color(0xFF1A2332),
      onSurfaceVariant: Color(0xFF4A5568),
      outline: outline,
      outlineVariant: Color(0xFFDDE3EA),
      surfaceContainerHighest: surfaceVariant,
    ),
    scaffoldBackgroundColor: background,
    textTheme: GoogleFonts.manropeTextTheme().copyWith(
      displayLarge: GoogleFonts.manrope(
        fontSize: 36,
        fontWeight: FontWeight.w800,
        color: const Color(0xFF1A2332),
      ),
      displayMedium: GoogleFonts.manrope(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF1A2332),
      ),
      headlineLarge: GoogleFonts.manrope(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF1A2332),
      ),
      headlineMedium: GoogleFonts.manrope(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF1A2332),
      ),
      titleLarge: GoogleFonts.manrope(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF1A2332),
      ),
      titleMedium: GoogleFonts.manrope(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF1A2332),
      ),
      titleSmall: GoogleFonts.manrope(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF1A2332),
      ),
      bodyLarge: GoogleFonts.manrope(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: const Color(0xFF1A2332),
      ),
      bodyMedium: GoogleFonts.manrope(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: const Color(0xFF4A5568),
      ),
      bodySmall: GoogleFonts.manrope(
        fontSize: 11,
        fontWeight: FontWeight.w400,
        color: const Color(0xFF8A9BB0),
      ),
      labelLarge: GoogleFonts.manrope(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF1A2332),
      ),
      labelMedium: GoogleFonts.manrope(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF4A5568),
      ),
      labelSmall: GoogleFonts.manrope(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: const Color(0xFF8A9BB0),
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: surface,
      elevation: 0,
      scrolledUnderElevation: 1,
      centerTitle: false,
      titleTextStyle: GoogleFonts.manrope(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF1A2332),
      ),
      iconTheme: const IconThemeData(color: Color(0xFF1A2332)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: surface,
      indicatorColor: primaryContainer,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return GoogleFonts.manrope(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: primary,
          );
        }
        return GoogleFonts.manrope(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: muted,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const IconThemeData(color: primary, size: 24);
        }
        return const IconThemeData(color: muted, size: 24);
      }),
      elevation: 3,
      height: 68,
    ),
    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surfaceVariant,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFDDE3EA), width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: errorColor, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: errorColor, width: 1.5),
      ),
      labelStyle: GoogleFonts.manrope(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: muted,
      ),
      hintStyle: GoogleFonts.manrope(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: outline,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: primary,
      foregroundColor: Colors.white,
      elevation: 4,
      shape: StadiumBorder(),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: surfaceVariant,
      selectedColor: primaryContainer,
      labelStyle: GoogleFonts.manrope(
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    ),
    dividerTheme: const DividerThemeData(
      color: Color(0xFFEEF2F6),
      thickness: 1,
      space: 0,
    ),
  );

  static ThemeData get darkTheme => ThemeData(
    useMaterial3: true,
    colorScheme: const ColorScheme.dark(
      primary: primaryLight,
      primaryContainer: Color(0xFF0D3A5C),
      secondary: Color(0xFF2EC090),
      secondaryContainer: Color(0xFF0A4A35),
      surface: Color(0xFF1A2332),
      error: Color(0xFFEF9A9A),
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: Color(0xFFE8EDF2),
      onSurfaceVariant: Color(0xFFB0BEC5),
      outline: Color(0xFF4A5568),
      outlineVariant: Color(0xFF2D3748),
      surfaceContainerHighest: Color(0xFF243040),
    ),
    scaffoldBackgroundColor: const Color(0xFF0F1724),
    textTheme: GoogleFonts.manropeTextTheme(ThemeData.dark().textTheme)
        .copyWith(
          displayLarge: GoogleFonts.manrope(
            fontSize: 36,
            fontWeight: FontWeight.w800,
            color: const Color(0xFFE8EDF2),
          ),
          titleLarge: GoogleFonts.manrope(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: const Color(0xFFE8EDF2),
          ),
          titleMedium: GoogleFonts.manrope(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: const Color(0xFFE8EDF2),
          ),
          bodyLarge: GoogleFonts.manrope(
            fontSize: 15,
            fontWeight: FontWeight.w400,
            color: const Color(0xFFE8EDF2),
          ),
          bodyMedium: GoogleFonts.manrope(
            fontSize: 13,
            fontWeight: FontWeight.w400,
            color: const Color(0xFFB0BEC5),
          ),
          bodySmall: GoogleFonts.manrope(
            fontSize: 11,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF6B7A8D),
          ),
          labelMedium: GoogleFonts.manrope(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: const Color(0xFFB0BEC5),
          ),
        ),
    appBarTheme: AppBarTheme(
      backgroundColor: const Color(0xFF1A2332),
      elevation: 0,
      scrolledUnderElevation: 1,
      titleTextStyle: GoogleFonts.manrope(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: const Color(0xFFE8EDF2),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: const Color(0xFF1A2332),
      indicatorColor: const Color(0xFF0D3A5C),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return GoogleFonts.manrope(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: primaryLight,
          );
        }
        return GoogleFonts.manrope(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: muted,
        );
      }),
      elevation: 3,
      height: 68,
    ),
  );
}
