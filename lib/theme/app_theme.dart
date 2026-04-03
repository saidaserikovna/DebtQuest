import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color bgDark = Color(0xFF0F172A);
  static const Color bgDeep = Color(0xFF111827);
  static const Color bgCard = Color(0xFF172036);
  static const Color bgCardLight = Color(0xFF23314D);
  static const Color primaryStart = Color(0xFF4F46E5);
  static const Color primaryEnd = Color(0xFF7C3AED);
  static const Color accent = Color(0xFF22D3EE);
  static const Color success = Color(0xFF10B981);
  static const Color danger = Color(0xFFF97316);
  static const Color warning = Color(0xFFEF4444);
  static const Color gold = Color(0xFFF6C453);
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFFA7B7D1);
  static const Color textMuted = Color(0xFF64748B);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryStart, primaryEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient coinGradient = LinearGradient(
    colors: [Color(0xFFF8D66D), Color(0xFFF59E0B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient backdropGradient = LinearGradient(
    colors: [Color(0xFF081120), Color(0xFF111827), Color(0xFF181A37)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static TextTheme get textTheme {
    final base = ThemeData.dark().textTheme;
    return GoogleFonts.spaceGroteskTextTheme(base).copyWith(
      displayLarge: GoogleFonts.orbitron(
        fontSize: 42,
        fontWeight: FontWeight.w800,
        color: textPrimary,
        letterSpacing: 1.2,
      ),
      displayMedium: GoogleFonts.orbitron(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: textPrimary,
      ),
      headlineMedium: GoogleFonts.orbitron(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: textPrimary,
      ),
      titleLarge: GoogleFonts.spaceGrotesk(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: textPrimary,
      ),
      titleMedium: GoogleFonts.spaceGrotesk(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: textPrimary,
      ),
      bodyLarge: GoogleFonts.spaceGrotesk(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: textPrimary,
      ),
      bodyMedium: GoogleFonts.spaceGrotesk(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: textSecondary,
      ),
      bodySmall: GoogleFonts.spaceGrotesk(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: textMuted,
      ),
    );
  }

  static BoxDecoration glassCard({
    double radius = 28,
    LinearGradient? gradient,
    Color borderColor = const Color(0x29FFFFFF),
    Color glowColor = const Color(0x334F46E5),
  }) {
    return BoxDecoration(
      gradient: gradient ??
          LinearGradient(
            colors: [
              Colors.white.withValues(alpha: 0.1),
              bgCard.withValues(alpha: 0.72),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor),
      boxShadow: [
        BoxShadow(
          color: glowColor,
          blurRadius: 28,
          spreadRadius: 1,
          offset: const Offset(0, 12),
        ),
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.28),
          blurRadius: 34,
          offset: const Offset(0, 16),
        ),
      ],
    );
  }

  static List<BoxShadow> glow(Color color, {double blur = 26}) {
    return [
      BoxShadow(
        color: color.withValues(alpha: 0.26),
        blurRadius: blur,
        spreadRadius: 1,
        offset: const Offset(0, 10),
      ),
    ];
  }

  static ThemeData get darkTheme => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.transparent,
        colorScheme: const ColorScheme.dark(
          primary: primaryStart,
          secondary: accent,
          surface: bgCard,
          error: warning,
        ),
        textTheme: textTheme,
        useMaterial3: true,
        splashColor: accent.withValues(alpha: 0.16),
        highlightColor: Colors.white.withValues(alpha: 0.04),
        appBarTheme: AppBarTheme(
          centerTitle: false,
          backgroundColor: Colors.transparent,
          elevation: 0,
          titleTextStyle: textTheme.titleLarge,
          iconTheme: const IconThemeData(color: textPrimary),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white.withValues(alpha: 0.06),
          hintStyle: const TextStyle(color: textMuted),
          labelStyle: const TextStyle(color: textSecondary),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 18,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(22),
            borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(22),
            borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(22),
            borderSide: const BorderSide(color: accent, width: 1.4),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
            backgroundColor: primaryStart,
            foregroundColor: textPrimary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            textStyle: GoogleFonts.spaceGrotesk(
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
      );
}
