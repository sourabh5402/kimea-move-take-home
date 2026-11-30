import 'package:flutter/material.dart';

/// Design tokens from DESIGN.md (Home UI, revisions 2–5).
class K {
  /// AA contrast variant, built with --dart-define=AA=true (served at /contrast/).
  static const aa = bool.fromEnvironment('AA');

  // Shell
  static const shell = Color(0xFF111C38);
  static const shell2 = Color(0xFF1A2748);
  static const shellTx = aa ? Color(0xFFC8D0E4) : Color(0xFFAEB8D2);
  static const shellTx2 = aa ? Color(0xFFB0BBD6) : Color(0xFF95A1C0);
  static const accent = aa ? Color(0xFF9CC6F0) : Color(0xFFB9D7F4); // light sky
  static const field = aa ? Color(0xFFECEDF0) : Color(0xFFF5F5F5);
  static const pink = aa ? Color(0xFFC92A5B) : Color(0xFFFF7B9A); // AA: white text 5.3:1

  // Ink and neutrals
  static const navy = Color(0xFF1B2E5E);
  static const g0 = Color(0xFFFFFFFF);
  static const g1 = Color(0xFFFAF7F1);
  static const g2 = aa ? Color(0xFFEAE3D6) : Color(0xFFF2EDE3);
  static const g3 = aa ? Color(0xFFD6CBB8) : Color(0xFFE6DFD2);
  static const g4 = aa ? Color(0xFFB3A891) : Color(0xFFCFC6B5);
  static const g5 = aa ? Color(0xFF5A6276) : Color(0xFF8A91A3); // AA: 4.6+ on white/sand
  static const g6 = aa ? Color(0xFF4C5367) : Color(0xFF646B80);
  static const g7 = aa ? Color(0xFF323950) : Color(0xFF434B63);
  static const g9 = aa ? Color(0xFF0D152E) : Color(0xFF16203B);
  static const sandTint = Color(0xFFFBF8F2);
  static const ink2 = Color(0xFF27314F);
  static const sand = Color(0xFFF6EEDF); // in-progress CPT pill
  static const brown = aa ? Color(0xFF66440F) : Color(0xFF7A5418);
  static const chipBlue = aa ? Color(0xFFDCEAFB) : Color(0xFFEAF2FC); // active filter chip / selected option

  // Data
  static const data = aa ? Color(0xFF5D71D8) : Color(0xFF7C8DE3);
  static const dataLight = aa ? Color(0xFFA6C8EF) : Color(0xFFB9D7F4);
  static const peach = aa ? Color(0xFFBA845C) : Color(0xFFE7CBB7); // 3:1 non-text

  // Status
  static const ok = aa ? Color(0xFF1D5A40) : Color(0xFF276B4E);
  static const okSoft = Color(0xFFE3F3EA);
  static const bad = aa ? Color(0xFF943422) : Color(0xFFA9412E);
  static const badSoft = Color(0xFFFCEAE5);

  static const notEligible = aa ? Color(0xFF9C9282) : Color(0xFFE6DFD2); // 3:1 non-text
  static const ringLine = aa ? Color(0xFF8A8170) : Color(0xFFCFC6B5); // invited ring, 3.9:1
  static const sans = 'PlusJakartaSans';
  static const mono = 'FiraCode';
}

/// Text style with an explicit wght axis (both bundled fonts are variable).
TextStyle kt(double size, double weight, Color color,
        {bool mono = false, double? spacing, TextDecoration? deco}) {
  // AA variant: every weight one notch heavier (+60 on the wght axis).
  if (K.aa) weight = (weight + 60).clamp(100, 850);
  return TextStyle(
      fontFamily: mono ? K.mono : K.sans,
      fontSize: size,
      color: color,
      fontWeight: FontWeight.values[((weight / 100).round() - 1).clamp(0, 8)],
      fontVariations: [FontVariation('wght', weight)],
      letterSpacing: spacing == null ? null : spacing * size / 100,
      decoration: deco,
      decorationColor: color,
      height: 1.25,
    );
}

ThemeData kimiaTheme() => ThemeData(
      fontFamily: K.sans,
      scaffoldBackgroundColor: K.shell,
      colorScheme: ColorScheme.fromSeed(seedColor: K.navy, primary: K.navy),
      useMaterial3: true,
    );
