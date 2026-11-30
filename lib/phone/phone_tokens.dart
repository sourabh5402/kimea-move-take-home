import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart';

/// Patient phone app tokens (DESIGN.md: "Patient app: Pain check UI" and
/// "Result screen UI", typography from "Patient phone app typography").
class P {
  // Surfaces and ink
  static const cream = Color(0xFFFBF8F3);
  static const card = Color(0xFFFFFFFF);
  static const line = Color(0xFFECE5DA);
  static const line2 = Color(0xFFE2D9CB);
  static const noneBorder = Color(0xFFCDBFAE);
  static const ink = Color(0xFF16203B);
  static const ink2 = Color(0xFF4A5370);
  static const ink3 = Color(0xFF6B7189);
  static const okGreen = Color(0xFF2F7A57);
  static const heroNeutral = Color(0xFFD3EBF0); // pain hero before a score is chosen
  static const disabledFill = Color(0xFFE9E3D8); // disabled Continue

  // Theme (Teal, the current default of the five swatches)
  static const hero = Color(0xFF0F4C5C);
  static const acc = Color(0xFF1B6E85);
  static const accL = Color(0xFF7FD6E3);
  static const tealSoft = Color(0xFFE3F1F4);
  static Color accTrack = mix(acc, const Color(0xFFFFFFFF), .87);
  static Color accChip = mix(acc, const Color(0xFFFFFFFF), .90);

  // Streak: its own orange, separate from the pain spectrum and the brand
  static const orange = Color(0xFFE8833A);
  static const orangeText = Color(0xFFC4621F);
  static const goalText = Color(0xFFB5561C);
  static const trophy = Color(0xFFC98A5E);
  static const nextNode = Color(0xFFE3A779);
  static const doneLine = Color(0xFFF0AE7E);

  // Low-confidence list
  static const amberBox = Color(0xFFD9962B);
  static const amberText = Color(0xFF9A6412);
  static const amberSoft = Color(0xFFFCEFD6);

  // End-label chips on the pain scale
  static const loText = Color(0xFF2F65B8);
  static const loBg = Color(0xFFE2ECFA);
  static const hiText = Color(0xFFB9352F);
  static const hiBg = Color(0xFFFBE4E1);

  /// One colour per pain score 0–10: blue → teal → green → yellow → amber → orange → red.
  static const spectrum = [
    Color(0xFF3C8DD0),
    Color(0xFF3B7DD8),
    Color(0xFF2F94C4),
    Color(0xFF22A0A0),
    Color(0xFF4FAE6A),
    Color(0xFFE2B93B),
    Color(0xFFEBA132),
    Color(0xFFE8832E),
    Color(0xFFDE6A2E),
    Color(0xFFD04E33),
    Color(0xFFB9352F),
  ];
  static const words = [
    'No pain',
    'Very mild',
    'Mild',
    'Mild',
    'Moderate',
    'Moderate',
    'Moderate',
    'Severe',
    'Severe',
    'Severe',
    'Worst pain',
  ];

  /// Shared motion curve from the HTML prototype: cubic-bezier(.2,.8,.2,1).
  static const ease = Cubic(.2, .8, .2, 1);

  static const text = 'Aleo';
  static const num = 'AtkinsonMono';
}

/// `a` moved toward `b` by `k` (0 = a, 1 = b), like the prototype's mix().
Color mix(Color a, Color b, double k) => Color.lerp(a, b, k)!;

/// Spectrum colour at a continuous score t in 0..1.
Color painColor(double t) {
  final k = t.clamp(0.0, .999) * (P.spectrum.length - 1);
  final i = k.floor();
  return mix(P.spectrum[i], P.spectrum[i + 1], k - i);
}

/// Hero tint: the score colour mixed 84% toward cream.
Color painTint(double t) => mix(painColor(t), P.cream, .84);

/// Selected-number text: navy on the yellow/amber scores (5–7), white elsewhere.
Color painOn(int v) => (v >= 5 && v <= 7) ? P.ink : const Color(0xFFFFFFFF);

/// Phone text style. Aleo for words, Atkinson Hyperlegible Mono for numbers
/// and critical info. Both fonts are variable, so the wght axis is set too.
TextStyle pt(
  double size,
  double weight,
  Color color, {
  bool num = false,
  double? spacing,
  double height = 1.3,
  TextDecoration? deco,
}) => TextStyle(
  fontFamily: num ? P.num : P.text,
  fontSize: size,
  color: color,
  fontWeight: FontWeight.values[((weight / 100).round() - 1).clamp(0, 8)],
  fontVariations: [FontVariation('wght', weight)],
  letterSpacing: spacing == null ? null : spacing * size,
  height: height,
  decoration: deco,
  decorationColor: color,
);
