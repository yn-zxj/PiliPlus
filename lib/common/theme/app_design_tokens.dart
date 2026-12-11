import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Continuous corner scale mirroring Assetly's AppCorner design tokens.
abstract final class AppCorner {
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 28;
  static const double full = 999;

  /// Concentric inner radius helper (`max(0, outerRadius - inset)`).
  static double concentric(double outerRadius, double inset) =>
      math.max(0.0, outerRadius - inset);
}

/// Continuous-corner shapes using [RoundedSuperellipseBorder] (iOS squircle).
abstract final class AppShape {
  static RoundedSuperellipseBorder all(
    double corner, {
    Color? border,
    double width = 1,
  }) => RoundedSuperellipseBorder(
    borderRadius: BorderRadius.circular(corner),
    side: border == null
        ? BorderSide.none
        : BorderSide(color: border, width: width),
  );

  static RoundedSuperellipseBorder top(
    double corner, {
    Color? border,
    double width = 1,
  }) => RoundedSuperellipseBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(corner)),
    side: border == null
        ? BorderSide.none
        : BorderSide(color: border, width: width),
  );

  static const pill = RoundedSuperellipseBorder(
    borderRadius: BorderRadius.all(Radius.circular(AppCorner.full)),
  );

  static const circle = CircleBorder();

  static AppInputBorder input({
    Color? border,
    double width = 1,
    double corner = AppCorner.md,
  }) => AppInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(corner)),
    borderSide: border == null
        ? BorderSide.none
        : BorderSide(color: border, width: width),
  );
}

/// Rounded-superellipse input border matching Assetly's continuous-corner system.
class AppInputBorder extends InputBorder {
  const AppInputBorder({
    super.borderSide = BorderSide.none,
    this.borderRadius = const BorderRadius.all(Radius.circular(AppCorner.md)),
  });

  final BorderRadius borderRadius;

  RoundedSuperellipseBorder get _shape =>
      RoundedSuperellipseBorder(borderRadius: borderRadius, side: borderSide);

  @override
  bool get isOutline => false;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(borderSide.width);

  @override
  AppInputBorder copyWith({
    BorderSide? borderSide,
    BorderRadius? borderRadius,
  }) => AppInputBorder(
    borderSide: borderSide ?? this.borderSide,
    borderRadius: borderRadius ?? this.borderRadius,
  );

  @override
  AppInputBorder scale(double t) => AppInputBorder(
    borderSide: borderSide.scale(t),
    borderRadius: borderRadius * t,
  );

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      _shape.getInnerPath(rect, textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      _shape.getOuterPath(rect, textDirection: textDirection);

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0,
    double gapPercentage = 0,
    TextDirection? textDirection,
  }) {
    if (borderSide.style == BorderStyle.none || borderSide.width == 0) return;
    _shape.paint(canvas, rect, textDirection: textDirection);
  }

  @override
  bool operator ==(Object other) =>
      other is AppInputBorder &&
      other.borderSide == borderSide &&
      other.borderRadius == borderRadius;

  @override
  int get hashCode => Object.hash(borderSide, borderRadius);
}

/// Assetly / FlClash slide + fade page transition.
class AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const AppPageTransitionsBuilder();

  static const duration = Duration(milliseconds: 300);
  static final _slide = CurveTween(curve: Curves.easeInOutCubicEmphasized);
  static final _in = Tween<double>(begin: 0, end: 1).chain(
    CurveTween(curve: const Interval(.04, .46, curve: Curves.easeOutCubic)),
  );
  static final _out = Tween<double>(
    begin: 1,
    end: 0,
  ).chain(CurveTween(curve: const Interval(0, .22, curve: Curves.easeIn)));

  @override
  Duration get transitionDuration => duration;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (route.isFirst) return child;
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final enter = Tween<Offset>(
      begin: const Offset(.18, 0),
      end: Offset.zero,
    ).chain(_slide).animate(animation);
    final leave = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(-.08, 0),
    ).chain(_slide).animate(secondaryAnimation);
    return SlideTransition(
      position: leave,
      child: FadeTransition(
        opacity: _out.animate(secondaryAnimation),
        child: SlideTransition(
          position: enter,
          child: FadeTransition(opacity: _in.animate(animation), child: child),
        ),
      ),
    );
  }
}

/// Lifts low-luminance accent colors in dark mode to preserve WCAG AA contrast
/// (>= 4.5:1 on `#151518` dark card surfaces).
Color resolveAdaptivePrimary(Color seedAccent, {required bool isDark}) {
  if (!isDark) return seedAccent;
  if (seedAccent.computeLuminance() >= 0.36) return seedAccent;
  final hsl = HSLColor.fromColor(seedAccent);
  if (hsl.saturation < 0.15) {
    return hsl.withLightness(math.max(hsl.lightness, 0.80)).toColor();
  }
  final lifted = hsl
      .withLightness(math.max(hsl.lightness, 0.68))
      .withSaturation(math.min(hsl.saturation, 0.85))
      .toColor();
  if (lifted.computeLuminance() < 0.36) {
    return hsl
        .withLightness(0.76)
        .withSaturation(math.min(hsl.saturation, 0.82))
        .toColor();
  }
  return lifted;
}

/// Semantic surface & hairline border tokens mirroring Assetly's ThemeExtension.
class PiliSurfaceColors extends ThemeExtension<PiliSurfaceColors> {
  const PiliSurfaceColors({
    required this.border,
    required this.muted,
    required this.mutedForeground,
    required this.card,
    required this.accent,
    required this.background,
    required this.primary,
    required this.onPrimary,
    required this.container,
    required this.onContainer,
    required this.isDark,
  });

  final Color border;
  final Color muted;
  final Color mutedForeground;
  final Color card;
  final Color accent;
  final Color background;
  final Color primary;
  final Color onPrimary;
  final Color container;
  final Color onContainer;
  final bool isDark;

  static PiliSurfaceColors fallback(ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    final scheme = theme.colorScheme;
    return PiliSurfaceColors(
      border: isDark ? const Color(0xFF2B2B31) : const Color(0xFFE5E5EA),
      muted: isDark ? const Color(0xFF212125) : const Color(0xFFF1F1F4),
      mutedForeground: isDark
          ? const Color(0xFFA0A0A8)
          : const Color(0xFF63636E),
      card: isDark ? const Color(0xFF151518) : Colors.white,
      accent: scheme.primary,
      background: scheme.surface,
      primary: scheme.primary,
      onPrimary: scheme.onPrimary,
      container: scheme.secondaryContainer,
      onContainer: scheme.onSecondaryContainer,
      isDark: isDark,
    );
  }

  @override
  PiliSurfaceColors copyWith({
    Color? border,
    Color? muted,
    Color? mutedForeground,
    Color? card,
    Color? accent,
    Color? background,
    Color? primary,
    Color? onPrimary,
    Color? container,
    Color? onContainer,
    bool? isDark,
  }) => PiliSurfaceColors(
    border: border ?? this.border,
    muted: muted ?? this.muted,
    mutedForeground: mutedForeground ?? this.mutedForeground,
    card: card ?? this.card,
    accent: accent ?? this.accent,
    background: background ?? this.background,
    primary: primary ?? this.primary,
    onPrimary: onPrimary ?? this.onPrimary,
    container: container ?? this.container,
    onContainer: onContainer ?? this.onContainer,
    isDark: isDark ?? this.isDark,
  );

  @override
  PiliSurfaceColors lerp(covariant PiliSurfaceColors? other, double t) =>
      other == null
      ? this
      : PiliSurfaceColors(
          border: Color.lerp(border, other.border, t)!,
          muted: Color.lerp(muted, other.muted, t)!,
          mutedForeground: Color.lerp(
            mutedForeground,
            other.mutedForeground,
            t,
          )!,
          card: Color.lerp(card, other.card, t)!,
          accent: Color.lerp(accent, other.accent, t)!,
          background: Color.lerp(background, other.background, t)!,
          primary: Color.lerp(primary, other.primary, t)!,
          onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
          container: Color.lerp(container, other.container, t)!,
          onContainer: Color.lerp(onContainer, other.onContainer, t)!,
          isDark: t < .5 ? isDark : other.isDark,
        );
}

extension PiliSurfaceThemeExt on BuildContext {
  PiliSurfaceColors get surfaceColors {
    final theme = Theme.of(this);
    return theme.extension<PiliSurfaceColors>() ??
        PiliSurfaceColors.fallback(theme);
  }
}
