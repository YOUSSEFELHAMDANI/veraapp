import 'package:flutter/material.dart';

/// VERA design tokens: one place for spacing, radii, component sizes and
/// semantic colors. Screens should use these instead of ad-hoc numbers.

/// Spacing scale (logical pixels).
abstract final class VeraSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double base = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;

  /// Horizontal page gutter used by every marketplace screen.
  static const double pageGutter = base;
}

/// Corner radius scale.
abstract final class VeraRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double pill = 100;
}

/// Component dimensions shared across screens.
abstract final class VeraSize {
  static const double buttonHeight = 52;
  static const double inputHeight = 52;
  static const double appBarHeight = 56;
  static const double minTouchTarget = 48;
  static const double iconSm = 20;
  static const double iconMd = 24;
  static const double categoryIconBox = 52;
}

/// Motion durations.
abstract final class VeraMotion {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration standard = Duration(milliseconds: 240);
  static const Duration slow = Duration(milliseconds: 400);
}

/// Semantic colors that change with the theme. Read them with
/// `Theme.of(context).extension<VeraColors>()!`.
@immutable
class VeraColors extends ThemeExtension<VeraColors> {
  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color brand;
  final Color brandStrong;
  final Color brandSoft;
  final Color onBrand;
  /// Text and icons placed on always-light gradients or tiles.
  final Color onLightSurface;
  final Color onLightSurfaceMuted;

  const VeraColors({
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.brand,
    required this.brandStrong,
    required this.brandSoft,
    required this.onBrand,
    required this.onLightSurface,
    required this.onLightSurfaceMuted,
  });

  static const VeraColors light = VeraColors(
    background: Color(0xFFFFF8F3),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFFFFFFF),
    border: Color(0xFFE5E5EA),
    textPrimary: Color(0xFF202024),
    textSecondary: Color(0xFF62626C),
    textMuted: Color(0xFF8A8A94),
    brand: Color(0xFFEFA9B8),
    brandStrong: Color(0xFFD898AA),
    brandSoft: Color(0xFFF6D9E4),
    onBrand: Color(0xFFFFFFFF),
    onLightSurface: Color(0xFF202024),
    onLightSurfaceMuted: Color(0xFF4A4A54),
  );

  static const VeraColors dark = VeraColors(
    background: Color(0xFF121214),
    surface: Color(0xFF1C1C20),
    surfaceElevated: Color(0xFF242428),
    border: Color(0xFF36363D),
    textPrimary: Color(0xFFF5F5F7),
    textSecondary: Color(0xFFB8B8C2),
    textMuted: Color(0xFF92929D),
    brand: Color(0xFFEFA9B8),
    brandStrong: Color(0xFFEFA9B8),
    brandSoft: Color(0xFF3A2A31),
    onBrand: Color(0xFF121214),
    onLightSurface: Color(0xFF202024),
    onLightSurfaceMuted: Color(0xFF4A4A54),
  );

  @override
  VeraColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceElevated,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? brand,
    Color? brandStrong,
    Color? brandSoft,
    Color? onBrand,
    Color? onLightSurface,
    Color? onLightSurfaceMuted,
  }) {
    return VeraColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      brand: brand ?? this.brand,
      brandStrong: brandStrong ?? this.brandStrong,
      brandSoft: brandSoft ?? this.brandSoft,
      onBrand: onBrand ?? this.onBrand,
      onLightSurface: onLightSurface ?? this.onLightSurface,
      onLightSurfaceMuted: onLightSurfaceMuted ?? this.onLightSurfaceMuted,
    );
  }

  @override
  VeraColors lerp(ThemeExtension<VeraColors>? other, double t) {
    if (other is! VeraColors) return this;
    return VeraColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      brand: Color.lerp(brand, other.brand, t)!,
      brandStrong: Color.lerp(brandStrong, other.brandStrong, t)!,
      brandSoft: Color.lerp(brandSoft, other.brandSoft, t)!,
      onBrand: Color.lerp(onBrand, other.onBrand, t)!,
      onLightSurface: Color.lerp(onLightSurface, other.onLightSurface, t)!,
      onLightSurfaceMuted:
          Color.lerp(onLightSurfaceMuted, other.onLightSurfaceMuted, t)!,
    );
  }
}

extension VeraThemeContext on BuildContext {
  VeraColors get veraColors =>
      Theme.of(this).extension<VeraColors>() ?? VeraColors.light;
}
