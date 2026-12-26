// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

/// Semantic status colors exposed via [ThemeExtension] so light and dark
/// modes stay readable and token-driven across every screen.
@immutable
class StatusPalette extends ThemeExtension<StatusPalette> {
  const StatusPalette({
    required this.syncedFg,
    required this.syncedBg,
    required this.pendingFg,
    required this.pendingBg,
    required this.syncingFg,
    required this.syncingBg,
    required this.failedFg,
    required this.failedBg,
    required this.neutralFg,
    required this.neutralBg,
    required this.cardBorder,
    required this.subtleDivider,
    required this.warningBannerBg,
    required this.warningBannerFg,
  });

  final Color syncedFg;
  final Color syncedBg;
  final Color pendingFg;
  final Color pendingBg;
  final Color syncingFg;
  final Color syncingBg;
  final Color failedFg;
  final Color failedBg;
  final Color neutralFg;
  final Color neutralBg;
  final Color cardBorder;
  final Color subtleDivider;
  final Color warningBannerBg;
  final Color warningBannerFg;

  static const light = StatusPalette(
    syncedFg: Color(0xFF0F766E),
    syncedBg: Color(0xFFE6F4F1),
    pendingFg: Color(0xFFB45309),
    pendingBg: Color(0xFFFEF3C7),
    syncingFg: Color(0xFF0369A1),
    syncingBg: Color(0xFFE0F2FE),
    failedFg: Color(0xFFB91C1C),
    failedBg: Color(0xFFFEE2E2),
    neutralFg: Color(0xFF475569),
    neutralBg: Color(0xFFF1F5F9),
    cardBorder: Color(0xFFD6E0DD),
    subtleDivider: Color(0xFFE6ECEA),
    warningBannerBg: Color(0xFFFFF7ED),
    warningBannerFg: Color(0xFF9A3412),
  );

  static const dark = StatusPalette(
    syncedFg: Color(0xFF5EEAD4),
    syncedBg: Color(0xFF10322E),
    pendingFg: Color(0xFFFCD34D),
    pendingBg: Color(0xFF3B2806),
    syncingFg: Color(0xFF7DD3FC),
    syncingBg: Color(0xFF0C2D42),
    failedFg: Color(0xFFFCA5A5),
    failedBg: Color(0xFF3E1616),
    neutralFg: Color(0xFFCBD5E1),
    neutralBg: Color(0xFF23302E),
    cardBorder: Color(0xFF283A37),
    subtleDivider: Color(0xFF1F2F2C),
    warningBannerBg: Color(0xFF3A1E0A),
    warningBannerFg: Color(0xFFFDBA74),
  );

  @override
  StatusPalette copyWith({
    Color? syncedFg,
    Color? syncedBg,
    Color? pendingFg,
    Color? pendingBg,
    Color? syncingFg,
    Color? syncingBg,
    Color? failedFg,
    Color? failedBg,
    Color? neutralFg,
    Color? neutralBg,
    Color? cardBorder,
    Color? subtleDivider,
    Color? warningBannerBg,
    Color? warningBannerFg,
  }) => StatusPalette(
    syncedFg: syncedFg ?? this.syncedFg,
    syncedBg: syncedBg ?? this.syncedBg,
    pendingFg: pendingFg ?? this.pendingFg,
    pendingBg: pendingBg ?? this.pendingBg,
    syncingFg: syncingFg ?? this.syncingFg,
    syncingBg: syncingBg ?? this.syncingBg,
    failedFg: failedFg ?? this.failedFg,
    failedBg: failedBg ?? this.failedBg,
    neutralFg: neutralFg ?? this.neutralFg,
    neutralBg: neutralBg ?? this.neutralBg,
    cardBorder: cardBorder ?? this.cardBorder,
    subtleDivider: subtleDivider ?? this.subtleDivider,
    warningBannerBg: warningBannerBg ?? this.warningBannerBg,
    warningBannerFg: warningBannerFg ?? this.warningBannerFg,
  );

  @override
  StatusPalette lerp(ThemeExtension<StatusPalette>? other, double t) {
    if (other is! StatusPalette) return this;
    return StatusPalette(
      syncedFg: Color.lerp(syncedFg, other.syncedFg, t)!,
      syncedBg: Color.lerp(syncedBg, other.syncedBg, t)!,
      pendingFg: Color.lerp(pendingFg, other.pendingFg, t)!,
      pendingBg: Color.lerp(pendingBg, other.pendingBg, t)!,
      syncingFg: Color.lerp(syncingFg, other.syncingFg, t)!,
      syncingBg: Color.lerp(syncingBg, other.syncingBg, t)!,
      failedFg: Color.lerp(failedFg, other.failedFg, t)!,
      failedBg: Color.lerp(failedBg, other.failedBg, t)!,
      neutralFg: Color.lerp(neutralFg, other.neutralFg, t)!,
      neutralBg: Color.lerp(neutralBg, other.neutralBg, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      subtleDivider: Color.lerp(subtleDivider, other.subtleDivider, t)!,
      warningBannerBg: Color.lerp(warningBannerBg, other.warningBannerBg, t)!,
      warningBannerFg: Color.lerp(warningBannerFg, other.warningBannerFg, t)!,
    );
  }
}

extension StatusPaletteContext on BuildContext {
  StatusPalette get statusColors =>
      Theme.of(this).extension<StatusPalette>() ?? StatusPalette.light;
}

abstract final class AppTheme {
  static const _primaryLight = Color(0xFF0F766E);
  static const _primaryDark = Color(0xFF2DD4BF);
  static const _surfaceBgLight = Color(0xFFF3F6F5);
  static const _surfaceBgDark = Color(0xFF0D1514);
  static const _cardSurfaceLight = Color(0xFFFFFFFF);
  static const _cardSurfaceDark = Color(0xFF14201E);
  static const _inkLight = Color(0xFF0F1D1B);
  static const _inkDark = Color(0xFFECFDF5);
  static const _mutedInkLight = Color(0xFF475B57);
  static const _mutedInkDark = Color(0xFF9CB2AD);

  static ThemeData get light => _build(
    brightness: Brightness.light,
    primary: _primaryLight,
    onPrimary: Colors.white,
    scaffoldBg: _surfaceBgLight,
    cardSurface: _cardSurfaceLight,
    ink: _inkLight,
    mutedInk: _mutedInkLight,
    error: const Color(0xFFB91C1C),
    palette: StatusPalette.light,
  );

  static ThemeData get dark => _build(
    brightness: Brightness.dark,
    primary: _primaryDark,
    onPrimary: const Color(0xFF042F2E),
    scaffoldBg: _surfaceBgDark,
    cardSurface: _cardSurfaceDark,
    ink: _inkDark,
    mutedInk: _mutedInkDark,
    error: const Color(0xFFF87171),
    palette: StatusPalette.dark,
  );

  static ThemeData _build({
    required Brightness brightness,
    required Color primary,
    required Color onPrimary,
    required Color scaffoldBg,
    required Color cardSurface,
    required Color ink,
    required Color mutedInk,
    required Color error,
    required StatusPalette palette,
  }) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: brightness,
    ).copyWith(
      primary: primary,
      onPrimary: onPrimary,
      surface: cardSurface,
      onSurface: ink,
      onSurfaceVariant: mutedInk,
      error: error,
      outline: palette.cardBorder,
      outlineVariant: palette.subtleDivider,
    );

    final baseText = Typography.material2021().black.apply(
      bodyColor: ink,
      displayColor: ink,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBg,
      extensions: [palette],
      textTheme: baseText.copyWith(
        headlineSmall: baseText.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
        titleLarge: baseText.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
        titleMedium: baseText.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: -0.1,
        ),
        titleSmall: baseText.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
        bodyMedium: baseText.bodyMedium?.copyWith(
          height: 1.4,
          color: ink,
        ),
        bodySmall: baseText.bodySmall?.copyWith(
          height: 1.35,
          color: mutedInk,
        ),
        labelLarge: baseText.labelLarge?.copyWith(
          fontWeight: FontWeight.w600,
        ),
        labelMedium: baseText.labelMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: baseText.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
          color: ink,
        ),
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: cardSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: palette.cardBorder),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 44),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: onPrimary,
        elevation: 2,
        focusElevation: 3,
        hoverElevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scaffoldBg,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: palette.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: palette.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primary, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: error, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: error, width: 1.8),
        ),
        labelStyle: TextStyle(color: mutedInk, fontWeight: FontWeight.w500),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: palette.subtleDivider,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
