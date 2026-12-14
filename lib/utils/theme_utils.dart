import 'package:PiliPlus/common/theme/app_design_tokens.dart';
import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'package:PiliPlus/utils/font_utils.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoThemeData;
import 'package:flutter/foundation.dart' show PlatformDispatcher;
import 'package:flutter/services.dart' show Brightness, SystemUiOverlayStyle;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

abstract final class ThemeUtils {
  static late ThemeData lightTheme;

  static late ThemeData darkTheme;

  static late ThemeMode themeMode;

  static ThemeData get theme {
    if (themeMode == .dark ||
        (themeMode == .system &&
            PlatformDispatcher.instance.platformBrightness == .dark)) {
      return darkTheme;
    }
    return lightTheme;
  }

  static bool get isDarkMode => theme.isDark;

  static String themeUrl(bool isDark) =>
      'native.theme=${isDark ? 2 : 1}&night=${isDark ? 1 : 0}';

  static ThemeData getThemeData({
    required ColorScheme colorScheme,
    required bool isDynamic,
    bool isDark = false,
  }) {
    final fontWeight = Pref.appFontWeight;
    final fontFamily = FontUtils.fontFamily;
    final accent = colorScheme.primary;

    Color tint(Color base, double alpha) =>
        Color.alphaBlend(accent.withValues(alpha: alpha), base);

    // Assetly surface hierarchy: subtly tinted canvas -> crisp elevated card -> hairline border
    final background = isDark
        ? tint(const Color(0xFF0A0A0C), .06)
        : tint(const Color(0xFFF4F4F6), .04);
    final card = isDark ? const Color(0xFF151518) : Colors.white;
    final muted = isDark
        ? const Color(0xFF212125)
        : tint(const Color(0xFFF1F1F4), .05);
    final border = isDark ? const Color(0xFF2B2B31) : const Color(0xFFE5E5EA);
    final foreground = isDark
        ? const Color(0xFFFAFAFA)
        : const Color(0xFF0B0B0E);
    // WCAG 2.2 AA (>= 4.8:1) muted text color; also mapped to `outline` because
    // PiliPlus uses `colorScheme.outline` for secondary labels across pages.
    final mutedForeground = isDark
        ? const Color(0xFFA0A0A8)
        : const Color(0xFF63636E);

    final effectivePrimary = resolveAdaptivePrimary(accent, isDark: isDark);
    final onPrimary = effectivePrimary.computeLuminance() > 0.45
        ? const Color(0xFF0B0B0E)
        : Colors.white;

    final scheme = colorScheme.copyWith(
      primary: effectivePrimary,
      onPrimary: onPrimary,
      surface: background,
      onSurface: foreground,
      surfaceContainerLowest: isDark ? background : card,
      surfaceContainerLow: card,
      surfaceContainer: muted,
      surfaceContainerHigh: isDark
          ? const Color(0xFF242428)
          : tint(const Color(0xFFEFEFF2), .05),
      surfaceContainerHighest: isDark
          ? const Color(0xFF2A2A2F)
          : tint(const Color(0xFFEAEAEE), .05),
      onSurfaceVariant: mutedForeground,
      outline: mutedForeground,
      outlineVariant: border,
      surfaceTint: Colors.transparent,
      inverseSurface: foreground,
      // PiliPlus uses onInverseSurface for neutral skeleton & placeholder fills.
      onInverseSurface: isDark
          ? const Color(0xFF242428)
          : tint(const Color(0xFFECECF1), .04),
      error: isDark ? const Color(0xFFFF6B6E) : const Color(0xFFDC2F3C),
    );

    FontWeight resolveWeight(FontWeight fallback) =>
        fontWeight == .normal ? fallback : fontWeight;

    const fontFallback = <String>[
      'SF Pro Text',
      'PingFang SC',
      'Noto Sans CJK SC',
    ];

    final base = ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      fontFamily: fontFamily,
      fontFamilyFallback: fontFallback,
      // Assetly tactile language: spring swell via ElasticPress instead of heavy ink ripples.
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      visualDensity: VisualDensity.standard,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: AppPageTransitionsBuilder(),
          TargetPlatform.fuchsia: AppPageTransitionsBuilder(),
          TargetPlatform.linux: AppPageTransitionsBuilder(),
          TargetPlatform.windows: AppPageTransitionsBuilder(),
        },
      ),
    );

    final textTheme = base.textTheme.copyWith(
      displaySmall: TextStyle(
        fontSize: 36,
        height: 1.08,
        fontWeight: resolveWeight(FontWeight.w800),
        letterSpacing: -1.4,
        color: foreground,
        fontFamily: fontFamily,
        fontFamilyFallback: fontFallback,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      headlineLarge: TextStyle(
        fontSize: 30,
        height: 1.12,
        fontWeight: resolveWeight(FontWeight.w800),
        letterSpacing: -1.0,
        color: foreground,
        fontFamily: fontFamily,
        fontFamilyFallback: fontFallback,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      headlineMedium: TextStyle(
        fontSize: 24,
        height: 1.18,
        fontWeight: resolveWeight(FontWeight.w800),
        letterSpacing: -.6,
        color: foreground,
        fontFamily: fontFamily,
        fontFamilyFallback: fontFallback,
      ),
      titleLarge: TextStyle(
        fontSize: 19,
        height: 1.25,
        fontWeight: resolveWeight(FontWeight.w700),
        letterSpacing: -.3,
        color: foreground,
        fontFamily: fontFamily,
        fontFamilyFallback: fontFallback,
      ),
      titleMedium: TextStyle(
        fontSize: 15.5,
        height: 1.32,
        fontWeight: resolveWeight(FontWeight.w700),
        letterSpacing: -.1,
        color: foreground,
        fontFamily: fontFamily,
        fontFamilyFallback: fontFallback,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        height: 1.35,
        fontWeight: resolveWeight(FontWeight.w600),
        color: foreground,
        fontFamily: fontFamily,
        fontFamilyFallback: fontFallback,
      ),
      bodyLarge: TextStyle(
        fontSize: 15,
        height: 1.48,
        fontWeight: resolveWeight(FontWeight.w400),
        color: foreground,
        fontFamily: fontFamily,
        fontFamilyFallback: fontFallback,
      ),
      bodyMedium: TextStyle(
        fontSize: 13.5,
        height: 1.46,
        fontWeight: resolveWeight(FontWeight.w400),
        color: foreground,
        fontFamily: fontFamily,
        fontFamilyFallback: fontFallback,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        height: 1.36,
        fontWeight: resolveWeight(FontWeight.w400),
        color: mutedForeground,
        fontFamily: fontFamily,
        fontFamilyFallback: fontFallback,
      ),
      labelLarge: TextStyle(
        fontSize: 13.5,
        fontWeight: resolveWeight(FontWeight.w600),
        color: foreground,
        fontFamily: fontFamily,
        fontFamilyFallback: fontFallback,
      ),
      labelMedium: TextStyle(
        fontSize: 11.5,
        fontWeight: resolveWeight(FontWeight.w600),
        color: mutedForeground,
        fontFamily: fontFamily,
        fontFamilyFallback: fontFallback,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: resolveWeight(FontWeight.w500),
        color: mutedForeground,
        fontFamily: fontFamily,
        fontFamilyFallback: fontFallback,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );

    const pill = WidgetStatePropertyAll<OutlinedBorder>(AppShape.pill);
    const buttonPadding = WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: 18, vertical: 10),
    );
    final buttonText = WidgetStatePropertyAll(
      TextStyle(
        fontSize: 14,
        fontWeight: resolveWeight(FontWeight.w700),
        letterSpacing: -.1,
        fontFamily: fontFamily,
        fontFamilyFallback: fontFallback,
      ),
    );

    final overlayStyle =
        (isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
            .copyWith(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: isDark
                  ? Brightness.light
                  : Brightness.dark,
              statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
              systemNavigationBarColor: Colors.transparent,
              systemNavigationBarIconBrightness: isDark
                  ? Brightness.light
                  : Brightness.dark,
              systemStatusBarContrastEnforced: false,
              systemNavigationBarContrastEnforced: false,
            );

    final theme = base.copyWith(
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (_) => const Icon(LucideIcons.arrowLeft, size: 20),
        closeButtonIconBuilder: (_) => const Icon(LucideIcons.x, size: 20),
      ),
      dividerColor: border,
      dividerTheme: DividerThemeData(color: border, thickness: 1, space: 1),
      appBarTheme: AppBarTheme(
        elevation: 0,
        titleSpacing: 0,
        centerTitle: false,
        scrolledUnderElevation: 0,
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        foregroundColor: foreground,
        iconTheme: IconThemeData(color: foreground, size: 21),
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: resolveWeight(FontWeight.w700),
          letterSpacing: -.2,
          fontFamily: fontFamily,
          fontFamilyFallback: fontFallback,
          color: foreground,
        ),
        systemOverlayStyle: overlayStyle,
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        shape: AppShape.all(AppCorner.md, border: border),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: muted,
        isDense: true,
        hintStyle: TextStyle(color: mutedForeground, fontSize: 13.5),
        labelStyle: TextStyle(color: mutedForeground, fontSize: 13.5),
        floatingLabelStyle: TextStyle(
          color: scheme.primary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        prefixIconColor: mutedForeground,
        suffixIconColor: mutedForeground,
        border: WidgetStateInputBorder.resolveWith((states) {
          if (states.contains(WidgetState.error)) {
            return AppShape.input(
              border: scheme.error,
              width: states.contains(WidgetState.focused) ? 1.5 : 1.0,
            );
          }
          if (states.contains(WidgetState.focused)) {
            return AppShape.input(border: scheme.primary, width: 1.5);
          }
          return AppShape.input(border: border);
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          shape: pill,
          minimumSize: const WidgetStatePropertyAll(Size(48, 44)),
          padding: buttonPadding,
          elevation: const WidgetStatePropertyAll(0),
          shadowColor: const WidgetStatePropertyAll(Colors.transparent),
          textStyle: buttonText,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          shape: pill,
          minimumSize: const WidgetStatePropertyAll(Size(48, 44)),
          padding: buttonPadding,
          elevation: const WidgetStatePropertyAll(0),
          shadowColor: const WidgetStatePropertyAll(Colors.transparent),
          backgroundColor: WidgetStatePropertyAll(scheme.primary),
          foregroundColor: WidgetStatePropertyAll(scheme.onPrimary),
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          shape: pill,
          minimumSize: const WidgetStatePropertyAll(Size(48, 44)),
          padding: buttonPadding,
          side: WidgetStateProperty.resolveWith((states) {
            final color = states.contains(WidgetState.disabled)
                ? border
                : (isDark ? const Color(0xFF42424C) : const Color(0xFFC4C4CF));
            return BorderSide(color: color, width: 1.1);
          }),
          textStyle: WidgetStatePropertyAll(
            TextStyle(
              fontSize: 14,
              fontWeight: resolveWeight(FontWeight.w600),
              fontFamily: fontFamily,
              fontFamilyFallback: fontFallback,
            ),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          shape: pill,
          textStyle: WidgetStatePropertyAll(
            TextStyle(
              fontSize: 13.5,
              fontWeight: resolveWeight(FontWeight.w600),
              fontFamily: fontFamily,
              fontFamilyFallback: fontFallback,
            ),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          shape: const CircleBorder(),
          minimumSize: const Size(44, 44),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 0,
        highlightElevation: 0,
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        shape: AppShape.all(AppCorner.lg),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: muted,
        selectedColor: scheme.secondaryContainer,
        disabledColor: muted,
        side: BorderSide(color: border.withValues(alpha: .7)),
        shape: AppShape.pill,
        showCheckmark: false,
        labelStyle: TextStyle(
          fontSize: 12.5,
          fontWeight: resolveWeight(FontWeight.w600),
          color: foreground,
        ),
        secondaryLabelStyle: TextStyle(
          fontSize: 12.5,
          fontWeight: resolveWeight(FontWeight.w700),
          color: scheme.onSecondaryContainer,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? scheme.secondaryContainer
                : muted,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? scheme.onSecondaryContainer
                : mutedForeground,
          ),
          side: const WidgetStatePropertyAll(BorderSide.none),
          shape: pill,
          textStyle: const WidgetStatePropertyAll(
            TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 66,
        backgroundColor: card,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primary.withValues(alpha: isDark ? .2 : .12),
        indicatorShape: AppShape.pill,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 11,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? scheme.primary
                : mutedForeground,
          ),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: card,
        elevation: 0,
        selectedItemColor: scheme.primary,
        unselectedItemColor: mutedForeground,
        selectedLabelStyle: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w500,
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: Colors.transparent,
        indicatorColor: scheme.primary.withValues(alpha: isDark ? .2 : .12),
        indicatorShape: AppShape.pill,
        selectedIconTheme: IconThemeData(color: scheme.primary, size: 22),
        unselectedIconTheme: IconThemeData(color: mutedForeground, size: 22),
        selectedLabelTextStyle: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: foreground,
        ),
        unselectedLabelTextStyle: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w500,
          color: mutedForeground,
        ),
      ),
      tabBarTheme: TabBarThemeData(
        dividerColor: Colors.transparent,
        dividerHeight: 0,
        labelColor: scheme.primary,
        unselectedLabelColor: mutedForeground,
        splashBorderRadius: const BorderRadius.all(
          Radius.circular(AppCorner.full),
        ),
        overlayColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.hovered)) {
            return foreground.withValues(alpha: isDark ? .08 : .05);
          }
          return Colors.transparent;
        }),
        labelStyle: TextStyle(
          fontSize: 14,
          fontWeight: resolveWeight(FontWeight.w700),
          fontFamily: fontFamily,
          fontFamilyFallback: fontFallback,
        ),
        unselectedLabelStyle: TextStyle(
          fontSize: 14,
          fontWeight: resolveWeight(FontWeight.w500),
          fontFamily: fontFamily,
          fontFamilyFallback: fontFallback,
        ),
        indicatorSize: TabBarIndicatorSize.label,
      ),
      snackBarTheme: SnackBarThemeData(
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        shape: AppShape.all(AppCorner.md),
        actionTextColor: scheme.primary,
        closeIconColor: background.withValues(alpha: .8),
        backgroundColor: foreground,
        contentTextStyle: TextStyle(
          fontSize: 13,
          fontFamily: fontFamily,
          fontFamilyFallback: fontFallback,
          fontWeight: resolveWeight(FontWeight.w500),
          color: background,
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: card,
        elevation: 6,
        shadowColor: Colors.black.withValues(alpha: isDark ? .45 : .12),
        surfaceTintColor: Colors.transparent,
        shape: AppShape.all(AppCorner.lg, border: border),
        textStyle: textTheme.bodyMedium,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        // ignore: deprecated_member_use
        year2023: false,
        color: scheme.primary,
        linearTrackColor: muted,
        circularTrackColor: muted,
        refreshBackgroundColor: card,
        borderRadius: const BorderRadius.all(Radius.circular(AppCorner.full)),
      ),
      dialogTheme: DialogThemeData(
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: AppShape.all(AppCorner.xxl, border: isDark ? border : null),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyMedium,
        backgroundColor: card,
        constraints: const BoxConstraints(minWidth: 280, maxWidth: 420),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: card,
        modalBackgroundColor: card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        modalElevation: 0,
        dragHandleColor: mutedForeground.withValues(alpha: .45),
        dragHandleSize: const Size(38, 4),
        shape: AppShape.top(AppCorner.xxl),
      ),
      // ignore: deprecated_member_use
      sliderTheme: const SliderThemeData(year2023: false),
      tooltipTheme: TooltipThemeData(
        waitDuration: const Duration(milliseconds: 400),
        textStyle: TextStyle(
          fontSize: 12,
          color: background,
          fontFamily: fontFamily,
          fontFamilyFallback: fontFallback,
          fontWeight: resolveWeight(FontWeight.w500),
        ),
        decoration: BoxDecoration(
          color: foreground,
          borderRadius: BorderRadius.circular(AppCorner.sm),
        ),
      ),
      cupertinoOverrideTheme: CupertinoThemeData(
        selectionHandleColor: scheme.primary,
      ),
      switchTheme: SwitchThemeData(
        padding: .zero,
        materialTapTargetSize: .shrinkWrap,
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.onPrimary
              : mutedForeground,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? scheme.primary : muted,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? Colors.transparent
              : border,
        ),
      ),
      expansionTileTheme: const ExpansionTileThemeData(
        shape: Border(),
        collapsedShape: Border(),
      ),
      listTileTheme: ListTileThemeData(
        controlAffinity: .leading,
        iconColor: mutedForeground,
        textColor: foreground,
        shape: AppShape.all(AppCorner.md),
        titleTextStyle: textTheme.labelLarge,
        subtitleTextStyle: textTheme.bodySmall,
      ),
      extensions: [
        PiliSurfaceColors(
          border: border,
          muted: muted,
          mutedForeground: mutedForeground,
          card: card,
          accent: accent,
          background: background,
          primary: scheme.primary,
          onPrimary: scheme.onPrimary,
          container: scheme.secondaryContainer,
          onContainer: scheme.onSecondaryContainer,
          isDark: isDark,
        ),
      ],
    );
    if (isDark && Pref.isPureBlackTheme) {
      return darkenTheme(theme);
    }
    return theme;
  }

  static ThemeData darkenTheme(ThemeData theme) {
    final colorScheme = theme.colorScheme;
    final surface =
        theme.extension<PiliSurfaceColors>() ??
        PiliSurfaceColors.fallback(theme);
    const pureCard = Color(0xFF0E0E11);
    const pureBorder = Color(0xFF222228);
    const pureMuted = Color(0xFF18181D);
    return theme.copyWith(
      canvasColor: Colors.black,
      scaffoldBackgroundColor: Colors.black,
      appBarTheme: theme.appBarTheme.copyWith(
        backgroundColor: Colors.black,
      ),
      cardTheme: theme.cardTheme.copyWith(
        color: pureCard,
        shape: AppShape.all(AppCorner.md, border: pureBorder),
      ),
      dialogTheme: theme.dialogTheme.copyWith(
        backgroundColor: pureCard,
        shape: AppShape.all(AppCorner.xxl, border: pureBorder),
      ),
      bottomSheetTheme: theme.bottomSheetTheme.copyWith(
        backgroundColor: pureCard,
        modalBackgroundColor: pureCard,
      ),
      bottomNavigationBarTheme: theme.bottomNavigationBarTheme.copyWith(
        backgroundColor: pureCard,
      ),
      navigationBarTheme: theme.navigationBarTheme.copyWith(
        backgroundColor: pureCard,
      ),
      navigationRailTheme: theme.navigationRailTheme.copyWith(
        backgroundColor: Colors.black,
      ),
      popupMenuTheme: theme.popupMenuTheme.copyWith(
        color: pureCard,
        shape: AppShape.all(AppCorner.lg, border: pureBorder),
      ),
      colorScheme: colorScheme.copyWith(
        surface: Colors.black,
        surfaceContainerLowest: Colors.black,
        surfaceContainerLow: pureCard,
        surfaceContainer: pureMuted,
        outlineVariant: pureBorder,
      ),
      extensions: [
        surface.copyWith(
          background: Colors.black,
          card: pureCard,
          border: pureBorder,
          muted: pureMuted,
          isDark: true,
        ),
      ],
    );
  }
}
