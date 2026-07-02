import 'package:flutter/material.dart';
class AppTheme {
  static const _primary = Color(0xFF00E5FF);
  static const _secondary = Color(0xFF7C4DFF);
  static const _error = Color(0xFFFF5252);
  static const _success = Color(0xFF69F0AE);
  static const _bg = Color(0xFF090E1A);
  static const _surface = Color(0xFF111827);
  static const _card = Color(0xFF1A2235);

  static ThemeData get darkTheme => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: _bg,
        colorScheme: const ColorScheme.dark(
          primary: _primary,
          secondary: _secondary,
          error: _error,
          surface: _surface,
        ),
        textTheme: _textTheme,
        cardTheme: CardThemeData(
          color: _card,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: _bg,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: _textTheme.titleLarge?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        extensions: const [AppColors(
          primary: _primary,
          secondary: _secondary,
          error: _error,
          success: _success,
          bg: _bg,
          surface: _surface,
          card: _card,
        )],
      );

  static TextTheme get _textTheme => TextTheme(
        displayLarge: _inter(57, FontWeight.w700),
        displayMedium: _inter(45, FontWeight.w700),
        displaySmall: _inter(36, FontWeight.w600),
        headlineLarge: _inter(32, FontWeight.w600),
        headlineMedium: _inter(28, FontWeight.w600),
        headlineSmall: _inter(24, FontWeight.w600),
        titleLarge: _inter(22, FontWeight.w600),
        titleMedium: _inter(16, FontWeight.w500),
        titleSmall: _inter(14, FontWeight.w500),
        bodyLarge: _inter(16, FontWeight.w400),
        bodyMedium: _inter(14, FontWeight.w400),
        bodySmall: _inter(12, FontWeight.w400),
        labelLarge: _inter(14, FontWeight.w600),
        labelMedium: _inter(12, FontWeight.w500),
        labelSmall: _inter(11, FontWeight.w500),
      );

  static TextStyle _inter(double size, FontWeight weight) => TextStyle(
        fontFamily: 'Inter',
        fontSize: size,
        fontWeight: weight,
        color: Colors.white,
      );
}

class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.primary,
    required this.secondary,
    required this.error,
    required this.success,
    required this.bg,
    required this.surface,
    required this.card,
  });

  final Color primary;
  final Color secondary;
  final Color error;
  final Color success;
  final Color bg;
  final Color surface;
  final Color card;

  @override
  AppColors copyWith({
    Color? primary,
    Color? secondary,
    Color? error,
    Color? success,
    Color? bg,
    Color? surface,
    Color? card,
  }) => AppColors(
        primary: primary ?? this.primary,
        secondary: secondary ?? this.secondary,
        error: error ?? this.error,
        success: success ?? this.success,
        bg: bg ?? this.bg,
        surface: surface ?? this.surface,
        card: card ?? this.card,
      );

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      primary: Color.lerp(primary, other.primary, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      error: Color.lerp(error, other.error, t)!,
      success: Color.lerp(success, other.success, t)!,
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      card: Color.lerp(card, other.card, t)!,
    );
  }
}
