import 'dart:ui' show lerpDouble;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/prayer_schedule.dart';

class WaqtColors {
  // Light — Calm Alabaster & Deep Emerald
  static const Color lightBg = Color(0xFFF3F5F0);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFDFE3DC);
  static const Color lightGold = Color(0xFF8F6420);
  static const Color lightText = Color(0xFF16201C);
  static const Color lightTextMuted = Color(0xFF54625C);

  // Dark — Deep Black & Luminous Emerald
  static const Color darkBg = Color(0xFF000000);
  static const Color darkSurface = Color(0xFF0D1412);
  static const Color darkBorder = Color(0xFF1B2723);
  static const Color darkGold = Color(0xFFE0B462);
  static const Color darkText = Color(0xFFF1F5F3);
  static const Color darkTextMuted = Color(0xFF9BAEA6);

  /// Gold that stays legible on the dark hero gradients in both themes.
  static const Color heroGold = Color(0xFFF3CF87);
  static const Color danger = Color(0xFFE07A5F);
}

/// Colours that change with the accent picked in Settings.
class AccentColors {
  final Color light;
  final Color dark;
  final Color onDark;
  final List<Color> hero;
  final Color orb;

  const AccentColors({
    required this.light,
    required this.dark,
    required this.onDark,
    required this.hero,
    required this.orb,
  });

  static AccentColors of(AccentPalette palette) => switch (palette) {
        AccentPalette.emerald => const AccentColors(
            light: Color(0xFF0E5A4C),
            dark: Color(0xFF2EC4A0),
            onDark: Color(0xFF00211A),
            hero: [Color(0xFF0F6B59), Color(0xFF0A3F4A)],
            orb: Color(0xFF2EC4A0),
          ),
        AccentPalette.sapphire => const AccentColors(
            light: Color(0xFF1B4F8F),
            dark: Color(0xFF6FB1FF),
            onDark: Color(0xFF001B3A),
            hero: [Color(0xFF1F5BA3), Color(0xFF0F2F5C)],
            orb: Color(0xFF5AA2F5),
          ),
        AccentPalette.amethyst => const AccentColors(
            light: Color(0xFF5B3B96),
            dark: Color(0xFFB79CFF),
            onDark: Color(0xFF1E0B45),
            hero: [Color(0xFF6644A6), Color(0xFF35205F)],
            orb: Color(0xFF9C7BF0),
          ),
        AccentPalette.rosewood => const AccentColors(
            light: Color(0xFF8E3350),
            dark: Color(0xFFFF9DB5),
            onDark: Color(0xFF3D0718),
            hero: [Color(0xFF9A3A59), Color(0xFF561C33)],
            orb: Color(0xFFEE7F9C),
          ),
      };
}

/// Frosted-glass design tokens. With effects off, every token resolves to an
/// opaque colour and [blur] is 0, so nothing pays for a backdrop filter.
@immutable
class WaqtGlass extends ThemeExtension<WaqtGlass> {
  final double blur;
  final Color fillTop;
  final Color fillBottom;

  /// Used where content scrolls underneath: nav bar, app bars, sheets.
  final Color strongFill;
  final Color border;
  final Color shadow;
  final Color inputFill;
  final List<Color> backdrop;
  final List<Color> orbs;
  final List<Color> hero;

  const WaqtGlass({
    required this.blur,
    required this.fillTop,
    required this.fillBottom,
    required this.strongFill,
    required this.border,
    required this.shadow,
    required this.inputFill,
    required this.backdrop,
    required this.orbs,
    required this.hero,
  });

  bool get enabled => blur > 0;

  factory WaqtGlass.resolve({
    required Brightness brightness,
    required AccentPalette accent,
    required bool effects,
  }) {
    final a = AccentColors.of(accent);
    if (brightness == Brightness.dark) {
      return WaqtGlass(
        blur: effects ? 22 : 0,
        fillTop: effects ? const Color(0x1FFFFFFF) : WaqtColors.darkSurface,
        fillBottom: effects ? const Color(0x0FFFFFFF) : WaqtColors.darkSurface,
        strongFill:
            effects ? const Color(0xC70B1210) : const Color(0xFF0D1412),
        border: effects ? const Color(0x26FFFFFF) : WaqtColors.darkBorder,
        shadow: const Color(0x00000000),
        inputFill: effects ? const Color(0x17FFFFFF) : const Color(0xFF141E1B),
        backdrop: effects
            ? [Color.lerp(Colors.black, a.orb, 0.07)!, Colors.black]
            : const [WaqtColors.darkBg, WaqtColors.darkBg],
        orbs: effects
            ? [
                a.orb.withValues(alpha: 0.26),
                const Color(0xFF3B5BDB).withValues(alpha: 0.18),
                WaqtColors.darkGold.withValues(alpha: 0.10),
              ]
            : const [],
        hero: a.hero,
      );
    }
    return WaqtGlass(
      blur: effects ? 22 : 0,
      fillTop: effects ? const Color(0xC7FFFFFF) : WaqtColors.lightSurface,
      fillBottom: effects ? const Color(0x8FFFFFFF) : WaqtColors.lightSurface,
      strongFill: effects ? const Color(0xD9F8FAF7) : WaqtColors.lightSurface,
      border: effects ? const Color(0xE6FFFFFF) : WaqtColors.lightBorder,
      shadow: effects ? const Color(0x140B2A22) : const Color(0x00000000),
      inputFill: effects ? const Color(0xB3FFFFFF) : const Color(0xFFFFFFFF),
      backdrop: effects
          ? [
              Color.lerp(const Color(0xFFF7F8F4), a.orb, 0.12)!,
              const Color(0xFFF1F2EC),
            ]
          : const [WaqtColors.lightBg, WaqtColors.lightBg],
      orbs: effects
          ? [
              a.orb.withValues(alpha: 0.34),
              const Color(0xFF7FB5F0).withValues(alpha: 0.28),
              const Color(0xFFF0C36B).withValues(alpha: 0.26),
            ]
          : const [],
      hero: a.hero,
    );
  }

  static WaqtGlass of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<WaqtGlass>() ??
        WaqtGlass.resolve(
          brightness: theme.brightness,
          accent: AccentPalette.emerald,
          effects: true,
        );
  }

  @override
  WaqtGlass copyWith() => this;

  @override
  WaqtGlass lerp(covariant WaqtGlass? other, double t) {
    if (other == null) return this;
    List<Color> mix(List<Color> a, List<Color> b) => a.length != b.length
        ? (t < 0.5 ? a : b)
        : [for (var i = 0; i < a.length; i++) Color.lerp(a[i], b[i], t)!];
    return WaqtGlass(
      blur: lerpDouble(blur, other.blur, t)!,
      fillTop: Color.lerp(fillTop, other.fillTop, t)!,
      fillBottom: Color.lerp(fillBottom, other.fillBottom, t)!,
      strongFill: Color.lerp(strongFill, other.strongFill, t)!,
      border: Color.lerp(border, other.border, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      inputFill: Color.lerp(inputFill, other.inputFill, t)!,
      backdrop: mix(backdrop, other.backdrop),
      orbs: mix(orbs, other.orbs),
      hero: mix(hero, other.hero),
    );
  }
}

class WaqtTheme {
  static const String uiFont = 'HindSiliguri';
  static const String arabicFont = 'NotoNaskhArabic';

  static TextStyle arabicStyle({
    required double fontSize,
    double height = 1.9,
    FontWeight fontWeight = FontWeight.w500,
    Color? color,
  }) {
    return TextStyle(
      fontFamily: arabicFont,
      fontSize: fontSize,
      height: height,
      fontWeight: fontWeight,
      color: color,
    );
  }

  /// Transparent system bars so the backdrop runs edge to edge.
  static SystemUiOverlayStyle overlayStyle(Brightness brightness) {
    final icons =
        brightness == Brightness.dark ? Brightness.light : Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: icons,
      statusBarBrightness: brightness,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness: icons,
      systemNavigationBarContrastEnforced: false,
    );
  }

  static ThemeData light({
    AccentPalette accent = AccentPalette.emerald,
    bool effects = true,
  }) =>
      _build(Brightness.light, accent, effects);

  static ThemeData amoledDark({
    AccentPalette accent = AccentPalette.emerald,
    bool effects = true,
  }) =>
      _build(Brightness.dark, accent, effects);

  static ThemeData _build(
    Brightness brightness,
    AccentPalette accent,
    bool effects,
  ) {
    final isDark = brightness == Brightness.dark;
    final a = AccentColors.of(accent);
    final glass = WaqtGlass.resolve(
      brightness: brightness,
      accent: accent,
      effects: effects,
    );
    final primary = isDark ? a.dark : a.light;
    final onPrimary = isDark ? a.onDark : Colors.white;
    final text = isDark ? WaqtColors.darkText : WaqtColors.lightText;
    final muted = isDark ? WaqtColors.darkTextMuted : WaqtColors.lightTextMuted;
    final surface = isDark ? WaqtColors.darkSurface : WaqtColors.lightSurface;
    final hairline =
        isDark ? const Color(0x1FFFFFFF) : const Color(0x1A16201C);
    final soft = primary.withValues(alpha: isDark ? 0.22 : 0.13);

    final scheme = (isDark
            ? const ColorScheme.dark()
            : const ColorScheme.light())
        .copyWith(
      primary: primary,
      onPrimary: onPrimary,
      secondary: isDark ? WaqtColors.darkGold : WaqtColors.lightGold,
      onSecondary: isDark ? const Color(0xFF241800) : Colors.white,
      secondaryContainer: Color.alphaBlend(soft, surface),
      onSecondaryContainer: primary,
      surface: surface,
      onSurface: text,
      onSurfaceVariant: muted,
      outline: isDark ? const Color(0x40FFFFFF) : const Color(0x3316201C),
      outlineVariant: hairline,
    );

    RoundedRectangleBorder rounded(double r) =>
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(r));

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: uiFont,
      fontFamilyFallback: const [arabicFont],
      colorScheme: scheme,
      extensions: [glass],
      // GlassBackground paints behind every route.
      scaffoldBackgroundColor: Colors.transparent,
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          for (final e in const PageTransitionsTheme().builders.entries)
            e.key: GlassPageTransitionsBuilder(e.value),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: overlayStyle(brightness),
        titleTextStyle: TextStyle(
          fontFamily: uiFont,
          fontFamilyFallback: const [arabicFont],
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: text,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: isDark ? const Color(0xFF111A17) : Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: rounded(26),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          backgroundColor: glass.inputFill,
          selectedBackgroundColor: soft,
          selectedForegroundColor: primary,
          foregroundColor: muted,
          side: BorderSide(color: hairline),
          visualDensity: VisualDensity.compact,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: glass.inputFill,
        selectedColor: soft,
        side: BorderSide(color: hairline),
        shape: const StadiumBorder(),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(shape: rounded(16)),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: rounded(16),
          side: BorderSide(color: primary.withValues(alpha: 0.35)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: glass.inputFill,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: hairline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: hairline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: soft,
        height: 66,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? primary : muted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          return IconThemeData(
            size: 22,
            color: states.contains(WidgetState.selected) ? primary : muted,
          );
        }),
      ),
      sliderTheme: SliderThemeData(
        inactiveTrackColor: primary.withValues(alpha: 0.22),
      ),
      dividerTheme: DividerThemeData(color: hairline, thickness: 1, space: 1),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor:
            isDark ? const Color(0xFF1B2A25) : WaqtColors.lightText,
        contentTextStyle: TextStyle(
          fontFamily: uiFont,
          color: isDark ? WaqtColors.darkText : Colors.white,
        ),
        shape: rounded(16),
      ),
    );
  }
}

/// Paints the aurora backdrop: a soft gradient plus three radial glows.
/// Radial gradients give the blurred look without running a blur.
class GlassBackground extends StatelessWidget {
  final Widget child;

  const GlassBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final glass = WaqtGlass.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: WaqtTheme.overlayStyle(Theme.of(context).brightness),
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: CustomPaint(painter: _AuroraPainter(glass)),
          ),
          child,
        ],
      ),
    );
  }
}

class _AuroraPainter extends CustomPainter {
  final WaqtGlass glass;

  const _AuroraPainter(this.glass);

  static const List<Alignment> _centers = [
    Alignment(-0.9, -0.85),
    Alignment(1.1, -0.1),
    Alignment(-0.6, 0.95),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: glass.backdrop,
        ).createShader(rect),
    );
    for (var i = 0; i < glass.orbs.length; i++) {
      final color = glass.orbs[i];
      final orb = Rect.fromCircle(
        center: _centers[i % _centers.length].withinRect(rect),
        radius: size.shortestSide * 0.85,
      );
      canvas.drawRect(
        rect,
        Paint()
          ..shader = RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
          ).createShader(orb),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AuroraPainter oldDelegate) =>
      oldDelegate.glass != glass;
}

/// Keeps each platform's own route transition (including iOS swipe-back and
/// Android predictive back) and gives every route its own backdrop, so
/// transparent scaffolds never show the page underneath.
class GlassPageTransitionsBuilder extends PageTransitionsBuilder {
  final PageTransitionsBuilder delegate;

  const GlassPageTransitionsBuilder(this.delegate);

  @override
  Duration get transitionDuration => delegate.transitionDuration;

  @override
  Duration get reverseTransitionDuration => delegate.reverseTransitionDuration;

  @override
  DelegatedTransitionBuilder? get delegatedTransition =>
      delegate.delegatedTransition;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return delegate.buildTransitions<T>(
      route,
      context,
      animation,
      secondaryAnimation,
      GlassBackground(child: child),
    );
  }
}
