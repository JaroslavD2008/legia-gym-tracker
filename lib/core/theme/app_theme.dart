import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

/// Semantic colours used across the app beyond the Material colour scheme.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.success,
    required this.danger,
    required this.gold,
    required this.info,
    required this.muted,
    required this.cardBorder,
  });

  final Color success;
  final Color danger;
  final Color gold;
  final Color info;
  final Color muted;
  final Color cardBorder;

  static const dark = AppColors(
    success: Color(0xFF2EE59D),
    danger: Color(0xFFFF5A6A),
    gold: Color(0xFFFFC24B),
    info: Color(0xFF5AB4FF),
    muted: Color(0xFF8B93A1),
    cardBorder: Color(0xFF262B34),
  );

  static const light = AppColors(
    success: Color(0xFF00A66E),
    danger: Color(0xFFE5394B),
    gold: Color(0xFFD99A00),
    info: Color(0xFF1E88E5),
    muted: Color(0xFF6B7380),
    cardBorder: Color(0xFFE3E7EC),
  );

  /// Accent colours for workout templates.
  static const templateAccents = <Color>[
    Color(0xFF2EE59D),
    Color(0xFF5AB4FF),
    Color(0xFFFF8A4C),
    Color(0xFFB57BFF),
    Color(0xFFFF5A8A),
    Color(0xFFFFC24B),
  ];

  static Color templateAccent(int index) =>
      templateAccents[index.abs() % templateAccents.length];

  @override
  AppColors copyWith({
    Color? success,
    Color? danger,
    Color? gold,
    Color? info,
    Color? muted,
    Color? cardBorder,
  }) =>
      AppColors(
        success: success ?? this.success,
        danger: danger ?? this.danger,
        gold: gold ?? this.gold,
        info: info ?? this.info,
        muted: muted ?? this.muted,
        cardBorder: cardBorder ?? this.cardBorder,
      );

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      success: Color.lerp(success, other.success, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      info: Color.lerp(info, other.info, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
    );
  }
}

extension AppColorsX on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}

abstract final class AppTheme {
  static const radius = 20.0;

  static ThemeData dark() {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFF2EE59D),
      onPrimary: Color(0xFF00281A),
      primaryContainer: Color(0xFF0F3B2B),
      onPrimaryContainer: Color(0xFFB7FADD),
      secondary: Color(0xFF5AB4FF),
      onSecondary: Color(0xFF00213D),
      secondaryContainer: Color(0xFF15304A),
      onSecondaryContainer: Color(0xFFCFE6FF),
      tertiary: Color(0xFFFFC24B),
      onTertiary: Color(0xFF3A2800),
      error: Color(0xFFFF5A6A),
      onError: Color(0xFF3D0007),
      surface: Color(0xFF0D0F13),
      onSurface: Color(0xFFF2F4F7),
      onSurfaceVariant: Color(0xFF9AA2AF),
      surfaceContainerLowest: Color(0xFF090B0E),
      surfaceContainerLow: Color(0xFF12151A),
      surfaceContainer: Color(0xFF171A20),
      surfaceContainerHigh: Color(0xFF1E222A),
      surfaceContainerHighest: Color(0xFF262B34),
      outline: Color(0xFF3A404B),
      outlineVariant: Color(0xFF262B34),
    );
    return _base(scheme, AppColors.dark);
  }

  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF00A66E),
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFC9F5E2),
      onPrimaryContainer: Color(0xFF003824),
      secondary: Color(0xFF1E88E5),
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFD6E9FB),
      onSecondaryContainer: Color(0xFF0A2E52),
      tertiary: Color(0xFFD99A00),
      onTertiary: Colors.white,
      error: Color(0xFFE5394B),
      onError: Colors.white,
      surface: Color(0xFFF4F6F8),
      onSurface: Color(0xFF12151A),
      onSurfaceVariant: Color(0xFF5F6773),
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: Color(0xFFFBFCFD),
      surfaceContainer: Colors.white,
      surfaceContainerHigh: Color(0xFFEFF2F5),
      surfaceContainerHighest: Color(0xFFE6EAEE),
      outline: Color(0xFFC5CBD3),
      outlineVariant: Color(0xFFE3E7EC),
    );
    return _base(scheme, AppColors.light);
  }

  static ThemeData _base(ColorScheme scheme, AppColors colors) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: scheme.brightness,
    );
    final text = base.textTheme.apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );
    final rounded = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      extensions: [colors],
      textTheme: text.copyWith(
        displaySmall: text.displaySmall?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -1),
        headlineMedium:
            text.headlineMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.8),
        headlineSmall:
            text.headlineSmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.5),
        titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.3),
        titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        labelLarge: text.labelLarge?.copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.2),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.4),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainer,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: BorderSide(color: colors.cardBorder),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        indicatorColor: scheme.primary.withValues(alpha: 0.16),
        surfaceTintColor: Colors.transparent,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((s) => TextStyle(
              fontSize: 12,
              fontWeight: s.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
              color: s.contains(WidgetState.selected) ? scheme.onSurface : scheme.onSurfaceVariant,
            )),
        iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
              color: s.contains(WidgetState.selected) ? scheme.primary : scheme.onSurfaceVariant,
            )),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: rounded,
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: rounded,
          side: BorderSide(color: scheme.outline),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(shape: rounded),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHigh,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.error, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: BorderSide(color: colors.cardBorder),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dividerTheme: DividerThemeData(color: colors.cardBorder, space: 1, thickness: 1),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          side: BorderSide(color: colors.cardBorder),
          selectedBackgroundColor: scheme.primary.withValues(alpha: 0.18),
          selectedForegroundColor: scheme.primary,
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      }),
    );
  }
}
