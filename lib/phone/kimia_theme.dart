import 'package:flutter/material.dart';

import 'phone_tokens.dart';

/// Semantic tokens for the patient app, organised the Flutter way:
///
/// * Standard roles go into [ColorScheme] and [TextTheme], so stock widgets
///   (FilledButton, TextButton, dialogs) pick them up with no extra code.
/// * App-specific roles (pain, streak, confidence) live in a [ThemeExtension],
///   [KimiaColors], read with `context.kc`.
/// * Spacing, radius, elevation and motion are plain const scales.
///
/// Widgets should use these names, never raw values. Raw values stay in
/// `phone_tokens.dart` as the palette these names point at.

// ── Colour ──────────────────────────────────────────────────────────────────

@immutable
class KimiaColors extends ThemeExtension<KimiaColors> {
  const KimiaColors({
    required this.surfacePage,
    required this.surfaceCard,
    required this.surfaceHero,
    required this.surfaceHeroCalm,
    required this.surfaceInverse,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.textOnColor,
    required this.borderSubtle,
    required this.borderDefault,
    required this.borderStrong,
    required this.actionPrimary,
    required this.actionSoft,
    required this.actionDisabled,
    required this.accentOnHero,
    required this.success,
    required this.streak,
    required this.streakText,
    required this.streakSoft,
    required this.streakMuted,
    required this.confidence,
    required this.confidenceText,
    required this.confidenceSoft,
    required this.pain,
  });

  // Surface: what things sit on
  final Color surfacePage, surfaceCard, surfaceHero, surfaceHeroCalm, surfaceInverse;
  // Text
  final Color textPrimary, textSecondary, textMuted, textOnColor;
  // Border
  final Color borderSubtle, borderDefault, borderStrong;
  // Action: buttons and links
  final Color actionPrimary, actionSoft, actionDisabled, accentOnHero;
  // Feedback and domain colours
  final Color success;
  final Color streak, streakText, streakSoft, streakMuted;
  final Color confidence, confidenceText, confidenceSoft;

  /// One colour per pain score 0–10. Use [painOn] for text on it.
  final List<Color> pain;

  Color painOn(int score) => painOnColor(score);

  static final light = KimiaColors(
    surfacePage: P.cream,
    surfaceCard: P.card,
    surfaceHero: P.hero,
    surfaceHeroCalm: P.heroNeutral,
    surfaceInverse: P.ink,
    textPrimary: P.ink,
    textSecondary: P.ink2,
    textMuted: P.ink3,
    textOnColor: Colors.white,
    borderSubtle: P.line,
    borderDefault: P.line2,
    borderStrong: P.noneBorder,
    actionPrimary: P.acc,
    actionSoft: P.accChip,
    actionDisabled: P.disabledFill,
    accentOnHero: P.accL,
    success: P.okGreen,
    streak: P.orange,
    streakText: P.orangeText, // also replaces goalText
    streakSoft: P.doneLine,
    streakMuted: P.trophy, // also replaces nextNode
    confidence: P.amberBox,
    confidenceText: P.amberText,
    confidenceSoft: P.amberSoft,
    pain: P.spectrum,
  );

  @override
  KimiaColors copyWith() => this;

  @override
  KimiaColors lerp(ThemeExtension<KimiaColors>? other, double t) => this;
}

Color painOnColor(int v) => (v >= 5 && v <= 7) ? P.ink : Colors.white;

extension KimiaThemeX on BuildContext {
  KimiaColors get kc => Theme.of(this).extension<KimiaColors>()!;
  TextTheme get kt => Theme.of(this).textTheme;
}

// ── Typography ──────────────────────────────────────────────────────────────

/// Nine text roles. Words use Aleo; for a number, call `.num` on any role.
class KType {
  static TextStyle _s(double size, double w, {double height = 1.3, double spacing = 0}) => TextStyle(
    fontFamily: P.text,
    fontSize: size,
    fontWeight: FontWeight.values[(w / 100).round() - 1],
    fontVariations: [FontVariation('wght', w)],
    height: height,
    letterSpacing: spacing * size,
  );

  static final display = _s(34, 600, height: 1.1, spacing: -.02); // score readout
  static final headline = _s(26, 700, height: 1.22, spacing: -.015); // screen titles
  static final title = _s(21, 700, height: 1.25, spacing: -.01); // sheet title
  static final titleSmall = _s(17, 600); // score word, number buttons
  static final button = _s(16, 600); // Continue, Save, Back home
  static final bodyStrong = _s(15, 600); // exercise names, list rows
  static final body = _s(14, 400, height: 1.4); // hints, descriptions
  static final label = _s(13, 600); // card labels, chips, links
  static final caption = _s(12, 500); // meta, week labels, small chips

  static TextTheme textTheme(KimiaColors c) => TextTheme(
    displaySmall: display.copyWith(color: c.textPrimary),
    headlineSmall: headline.copyWith(color: c.textPrimary),
    titleLarge: title.copyWith(color: c.textPrimary),
    titleMedium: titleSmall.copyWith(color: c.textSecondary),
    labelLarge: button,
    bodyLarge: bodyStrong.copyWith(color: c.textPrimary),
    bodyMedium: body.copyWith(color: c.textMuted),
    labelMedium: label.copyWith(color: c.textSecondary),
    labelSmall: caption.copyWith(color: c.textMuted),
  );
}

extension KNumeric on TextStyle {
  /// Same role, set in Atkinson Hyperlegible Mono (numbers and critical info).
  TextStyle get num => copyWith(fontFamily: P.num);
}

// ── Spacing, radius, elevation, motion ──────────────────────────────────────

/// 4 pt steps.
class KSpace {
  static const xs = 4.0, sm = 8.0, md = 12.0, lg = 16.0, xl = 24.0, xxl = 32.0;
  static const screen = xl; // side margin on every screen
}

class KRadius {
  static const sm = 6.0; // chips, checkboxes
  static const md = 10.0; // tags, icon buttons
  static const lg = 14.0; // buttons, toast
  static const xl = 16.0; // cards, number buttons
  static const sheet = 24.0; // bottom sheet top corners
  static const pill = 999.0;
}

class KElevation {
  static List<BoxShadow> raised(KimiaColors c) => [
    BoxShadow(
      color: c.surfaceHero.withValues(alpha: .3),
      offset: const Offset(0, 8),
      blurRadius: 18,
      spreadRadius: -14,
    ),
  ];
  static List<BoxShadow> overlay(KimiaColors c) => [
    BoxShadow(
      color: c.surfaceInverse.withValues(alpha: .28),
      offset: const Offset(0, 10),
      blurRadius: 24,
      spreadRadius: -10,
    ),
  ];
  static List<BoxShadow> sheet(KimiaColors c) => [
    BoxShadow(color: c.surfaceInverse.withValues(alpha: .18), offset: const Offset(0, -8), blurRadius: 30),
  ];
  static const scrimOpacity = .38;
}

class KMotion {
  static const fast = Duration(milliseconds: 200); // selection, checkbox
  static const base = Duration(milliseconds: 260); // toast, expand
  static const slow = Duration(milliseconds: 400); // screen change, sheet, hero tint
  static const ease = P.ease;
}

// ── Theme ───────────────────────────────────────────────────────────────────

ThemeData kimiaPhoneTheme() {
  final c = KimiaColors.light;
  return ThemeData(
    useMaterial3: true,
    fontFamily: P.text,
    scaffoldBackgroundColor: c.surfacePage,
    colorScheme: ColorScheme.light(
      primary: c.actionPrimary,
      onPrimary: c.textOnColor,
      secondary: c.accentOnHero,
      surface: c.surfacePage,
      onSurface: c.textPrimary,
      onSurfaceVariant: c.textMuted,
      outline: c.borderDefault,
      outlineVariant: c.borderSubtle,
      inverseSurface: c.surfaceInverse,
      onInverseSurface: c.textOnColor,
    ),
    textTheme: KType.textTheme(c),
    extensions: [c],
  );
}
