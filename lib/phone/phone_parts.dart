import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'phone_tokens.dart';

/// The pain face: a plain line face whose colour and expression follow the score.
/// [t] is the score in 0..1, [time] seconds (drives the blink and the pulse ring).
class PainFacePainter extends CustomPainter {
  PainFacePainter(this.t, this.time, {this.still = false, this.neutral = false});
  final double t;
  final double time;
  final bool still;

  /// Before a score is chosen: calm teal, flat mouth, so the face doesn't suggest an answer.
  final bool neutral;

  static double _l(double a, double b, double k) => a + (b - a) * k;

  Color _ramp(Color Function(Color) f) => f(neutral ? const Color(0xFF2B8FA6) : painColor(t));

  @override
  void paint(Canvas canvas, Size size) {
    // Drawn in the prototype's -115..115 viewBox, scaled to the widget.
    final s = size.shortestSide / 230;
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(s);

    final line = neutral ? const Color(0xFF2B8FA6) : painColor(t);
    final fill = _ramp((c) => mix(c, Colors.white, .8));
    final ink = _ramp((c) => mix(c, const Color(0xFF161A20), .42));

    // Soft glow underneath.
    canvas.drawCircle(
      const Offset(0, 14),
      80,
      Paint()
        ..color = const Color(0xFF2B8FA6).withValues(alpha: .18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );

    // Pulse ring from 7 up.
    final ro = math.max(0.0, (t - .65) / .35);
    if (ro > 0) {
      canvas.drawCircle(
        Offset.zero,
        100 + math.sin(time * 4) * 3 * ro,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = line.withValues(alpha: ro * .35),
      );
    }

    // Face disc: white, a soft tinted wash toward the edge, coloured outline.
    canvas.drawCircle(Offset.zero, 92, Paint()..color = Colors.white);
    const disc = Rect.fromLTRB(-92, -92, 92, 92);
    canvas.drawCircle(
      Offset.zero,
      92,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, -.3),
          radius: .7,
          colors: [fill.withValues(alpha: 0), fill.withValues(alpha: .9)],
        ).createShader(disc),
    );
    canvas.drawCircle(
      Offset.zero,
      92,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = line,
    );

    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = ink;

    // Eyes: round dots that squeeze into tight arcs as pain rises.
    final blink = (!still && (time % 4.2) < .12) ? .15 : 1.0;
    final eh = _l(9, 1.5, math.min(1, t * 1.2)) * blink;
    final ew = _l(7, 10, t);
    for (final x in [-32.0, 32.0]) {
      const y = -14.0;
      if (t < .6) {
        final r = Rect.fromCenter(center: Offset(x, y), width: ew / 2.4 * 2, height: eh * 2);
        canvas.drawOval(r, Paint()..color = ink);
        canvas.drawOval(r, stroke);
      } else {
        final p = Path()
          ..moveTo(x - ew, y + 2)
          ..quadraticBezierTo(x, y - _l(4, 10, (t - .6) / .4), x + ew, y + 2);
        canvas.drawPath(p, stroke);
      }
    }

    // Brows: the inner ends lift as pain rises (pain, not anger).
    final bo = _l(-46, -38, t), by = _l(-48, -60, t), bm = _l(-52, -46, t);
    final brow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..color = ink.withValues(alpha: _l(.35, 1, t));
    canvas.drawPath(
      Path()
        ..moveTo(-48, bo + 2)
        ..quadraticBezierTo(-32, bm, -14, by),
      brow,
    );
    canvas.drawPath(
      Path()
        ..moveTo(48, bo + 2)
        ..quadraticBezierTo(32, bm, 14, by),
      brow,
    );

    // Mouth: gentle smile → flat → frown.
    final mw = _l(30, 26, t), curve = neutral ? 0.0 : _l(16, -16, t), my = _l(30, 38, t);
    canvas.drawPath(
      Path()
        ..moveTo(-mw, my)
        ..quadraticBezierTo(0, my + curve * 2, mw, my),
      stroke,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(PainFacePainter old) => old.t != t || old.time != time || old.neutral != neutral;
}

/// Two oversized looping arcs behind the hero content.
class LoopsPainter extends CustomPainter {
  LoopsPainter(this.circles, this.color);
  final List<(double, double, double)> circles; // cx, cy, r in a 390-wide frame
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 390;
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 30 * k
      ..color = color;
    for (final (x, y, r) in circles) {
      canvas.drawCircle(Offset(x * k, y * k), r * k, p);
    }
  }

  @override
  bool shouldRepaint(LoopsPainter old) => old.color != color;
}

/// Full-bleed hero panel whose bottom edge curves outward.
class CurvedHero extends StatelessWidget {
  const CurvedHero({super.key, required this.height, required this.color, required this.child, this.animate = false});
  final double height;
  final Color color;
  final Widget child;
  final bool animate;
  static const radius = BorderRadius.vertical(bottom: Radius.elliptical(195, 44));
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: radius,
    child: AnimatedContainer(
      duration: animate ? const Duration(milliseconds: 400) : Duration.zero,
      height: height,
      color: color,
      child: child,
    ),
  );
}

/// True inside the desktop phone mock-up, where the fake status bar is drawn.
/// On a real phone the device shows its own, so the fake one is hidden.
class PhoneChrome extends InheritedWidget {
  const PhoneChrome({super.key, required this.fake, required super.child});
  final bool fake;
  static bool of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<PhoneChrome>()?.fake ?? true;
  @override
  bool updateShouldNotify(PhoneChrome old) => old.fake != fake;
}

/// iOS-like status bar for the prototype frame.
class StatusBar extends StatelessWidget {
  const StatusBar({super.key, this.color = P.ink});
  final Color color;
  @override
  Widget build(BuildContext context) => !PhoneChrome.of(context)
      ? const SizedBox(height: 50)
      : SizedBox(
          height: 50,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(30, 0, 26, 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('9:41', style: pt(15, 600, color, num: true)),
                const Spacer(),
                Icon(Icons.signal_cellular_alt_rounded, size: 17, color: color),
                const SizedBox(width: 4),
                Icon(Icons.wifi_rounded, size: 17, color: color),
                const SizedBox(width: 4),
                Icon(Icons.battery_full_rounded, size: 18, color: color),
              ],
            ),
          ),
        );
}

/// Frosted blur behind a translucent card.
class Frost extends StatelessWidget {
  const Frost({super.key, required this.radius, required this.sigma, required this.child});
  final double radius;
  final double sigma;
  final Widget child;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: BackdropFilter(
      filter: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
      child: child,
    ),
  );
}
