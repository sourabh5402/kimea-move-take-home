import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../widgets/icon.dart';
import 'confidence_sheet.dart';
import 'phone_parts.dart';
import 'phone_tokens.dart';

/// Result, the second screen after a session (DESIGN.md "Result screen UI", rev 11).
/// [arrived] turns true when the screen has slid in; it starts the donut and streak animations.
class ResultScreen extends StatefulWidget {
  const ResultScreen({
    super.key,
    required this.pain,
    required this.arrived,
    required this.onBack,
    required this.onEditPain,
    required this.onHome,
  });
  final int pain;
  final bool arrived;
  final VoidCallback onBack, onEditPain, onHome;

  // Demo data (fictional, as in the HTML prototype).
  static const name = 'Nora', setsDone = 11, setsTotal = 15, minutes = 12, streak = 6;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  /// Height of the pinned bottom dock (fade + Back home + follow-up link).
  static const _dockHeight = 132.0;

  /// Exercises the patient felt less confident about. Starts with what they marked during the session.
  Set<String> _lowConfidence = {
    for (final e in sessionExercises)
      if (e.markedInSet != null) e.name,
  };
  bool _sheet = false;

  int get pain => widget.pain;
  bool get arrived => widget.arrived;
  VoidCallback get onBack => widget.onBack;
  VoidCallback get onEditPain => widget.onEditPain;
  VoidCallback get onHome => widget.onHome;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: P.cream,
    child: Stack(
      children: [
        // The whole page (hero, back and support buttons, cards) scrolls as one piece,
        // so a long list never slides over the hero. Only the dock below stays put.
        Positioned.fill(
          child: SingleChildScrollView(
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: _Hero(pain: pain, arrived: arrived, onEditPain: onEditPain),
                ),
                Positioned(
                  top: 56,
                  left: 18,
                  child: _IconBtn(icon: 'nav-arrow-left', label: 'Back', onTap: onBack),
                ),
                Positioned(
                  top: 56,
                  right: 18,
                  child: _IconBtn(icon: 'headset-help', label: 'Contact support', filled: true, onTap: () {}),
                ),
                Padding(
                  // 362 = 50 status bar + 312, as in the prototype; the bottom leaves room for the dock.
                  padding: const EdgeInsets.fromLTRB(24, 362, 24, _dockHeight + 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _StreakCard(arrived: arrived),
                      const SizedBox(height: 16),
                      _ConfidenceList(
                        selected: _lowConfidence,
                        onAdd: () => setState(() => _sheet = true),
                        onRemove: (n) => setState(() => _lowConfidence = {..._lowConfidence}..remove(n)),
                      ),
                      const SizedBox(height: 16),
                      const _NextSession(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        // Solid hero-coloured status bar so scrolled content passes under it cleanly.
        const Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: ColoredBox(
            color: P.hero,
            child: StatusBar(color: Colors.white),
          ),
        ),
        // Back home and the follow-up link stay pinned to the bottom, above any scrolling content.
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            height: _dockHeight,
            padding: const EdgeInsets.fromLTRB(24, 22, 24, 22),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [P.cream.withValues(alpha: 0), P.cream, P.cream],
                stops: const [0, .3, 1],
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _HomePill(onTap: onHome),
                const SizedBox(height: 4),
                TextButton(
                  onPressed: () {},
                  style: TextButton.styleFrom(minimumSize: const Size(0, 34), foregroundColor: P.ink2),
                  child: Text(
                    'Request a follow-up session',
                    style: pt(14, 500, P.ink2, deco: TextDecoration.underline),
                  ),
                ),
              ],
            ),
          ),
        ),
        // Bottom sheet over the whole screen, hero included.
        Positioned.fill(
          child: ConfidenceSheet(
            open: _sheet,
            selected: _lowConfidence,
            onClose: () => setState(() => _sheet = false),
            onSave: (v) => setState(() {
              _lowConfidence = v;
              _sheet = false;
            }),
          ),
        ),
      ],
    ),
  );
}

class _Hero extends StatelessWidget {
  const _Hero({required this.pain, required this.arrived, required this.onEditPain});
  final int pain;
  final bool arrived;
  final VoidCallback onEditPain;
  @override
  Widget build(BuildContext context) => CurvedHero(
    height: 390,
    color: P.hero,
    child: Stack(
      alignment: Alignment.topCenter,
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: LoopsPainter(const [(350, 60, 120), (20, 300, 130)], Colors.white.withValues(alpha: .06)),
          ),
        ),
        Positioned(
          top: 79,
          child: Container(
            width: 172,
            height: 172,
            decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: .07)),
          ),
        ),
        Positioned(
          top: 94,
          child: Column(
            children: [
              _Donut(done: ResultScreen.setsDone, total: ResultScreen.setsTotal, arrived: arrived),
              const SizedBox(height: 20),
              Text('Well done, ${ResultScreen.name}!', style: pt(26, 700, Colors.white, spacing: -.015)),
              const SizedBox(height: 12),
              Row(
                children: [
                  _Tag(
                    children: [
                      const KIcon('clock', size: 15, color: Colors.white),
                      const SizedBox(width: 6),
                      Text('${ResultScreen.minutes}', style: pt(13, 600, Colors.white, num: true)),
                      const SizedBox(width: 4),
                      Text('min', style: pt(13, 400, Colors.white.withValues(alpha: .8))),
                    ],
                  ),
                  const SizedBox(width: 8),
                  _Tag(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: P.spectrum[pain]),
                      ),
                      const SizedBox(width: 6),
                      Text('Pain ', style: pt(13, 400, Colors.white.withValues(alpha: .8))),
                      Text(pain == 0 ? 'None' : '$pain/10', style: pt(13, 600, Colors.white, num: pain != 0)),
                      const SizedBox(width: 10),
                      Container(width: 1, height: 16, color: Colors.white.withValues(alpha: .2)),
                      Semantics(
                        button: true,
                        label: 'Edit pain score',
                        child: GestureDetector(
                          onTap: onEditPain,
                          behavior: HitTestBehavior.opaque,
                          child: MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 9),
                              child: Row(
                                children: [
                                  const KIcon('edit-pencil', size: 13, color: P.accL),
                                  const SizedBox(width: 4),
                                  ExcludeSemantics(child: Text('Edit', style: pt(12.5, 600, P.accL))),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _Tag extends StatelessWidget {
  const _Tag({required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Container(
    height: 32,
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(color: Colors.white.withValues(alpha: .12), borderRadius: BorderRadius.circular(10)),
    child: Row(mainAxisSize: MainAxisSize.min, children: children),
  );
}

/// Sets donut: the arc fills over 1 s once the screen arrives.
class _Donut extends StatelessWidget {
  const _Donut({required this.done, required this.total, required this.arrived});
  final int done, total;
  final bool arrived;
  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.of(context).disableAnimations;
    return Semantics(
      label: '$done of $total sets done',
      child: SizedBox(
        width: 142,
        height: 142,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: arrived ? done / total : 0),
          duration: still ? Duration.zero : const Duration(milliseconds: 1000),
          curve: const Interval(.2, 1, curve: P.ease),
          builder: (context, v, child) => CustomPaint(painter: _DonutPainter(v), child: child),
          child: ExcludeSemantics(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text('$done', style: pt(30, 600, Colors.white, num: true, spacing: -.02, height: 1)),
                    Text('/$total', style: pt(16, 500, Colors.white.withValues(alpha: .6), num: true)),
                  ],
                ),
                const SizedBox(height: 4),
                Text('sets done', style: pt(12.5, 500, Colors.white.withValues(alpha: .75))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter(this.v);
  final double v;
  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 120; // prototype viewBox is 120
    final c = size.center(Offset.zero);
    final r = 50 * k;
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12 * k
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(c, r, p..color = Colors.white.withValues(alpha: .16));
    if (v > 0) {
      canvas.drawArc(Rect.fromCircle(center: c, radius: r), -math.pi / 2, math.pi * 2 * v, false, p..color = P.accL);
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) => old.v != v;
}

class _IconBtn extends StatelessWidget {
  const _IconBtn({required this.icon, required this.label, required this.onTap, this.filled = false});
  final String icon, label;
  final VoidCallback onTap;
  final bool filled;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: filled ? Colors.white.withValues(alpha: .12) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: KIcon(icon, size: 22, color: Colors.white),
        ),
      ),
    ),
  );
}

/// Streak card: soft peach, frosted, overlapping the hero's curved edge.
class _StreakCard extends StatelessWidget {
  const _StreakCard({required this.arrived});
  final bool arrived;
  @override
  Widget build(BuildContext context) {
    final edge = Color.alphaBlend(Colors.white.withValues(alpha: .75), P.orange.withValues(alpha: .38));
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(color: P.hero.withValues(alpha: .3), offset: const Offset(0, 8), blurRadius: 18, spreadRadius: -14),
        ],
      ),
      child: Frost(
        radius: 18,
        sigma: 18,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: edge, width: 1.2),
            gradient: RadialGradient(
              center: Alignment.topRight,
              radius: 1.4,
              colors: [
                const Color(0xFFFFD6B8).withValues(alpha: .85),
                const Color(0xFFFFECDE).withValues(alpha: .78),
                const Color(0xFFFFF3EA).withValues(alpha: .74),
              ],
              stops: const [0, .55, 1],
            ),
          ),
          child: Stack(
            children: [
              const Positioned.fill(child: CustomPaint(painter: _RingsPainter())),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: P.orange, borderRadius: BorderRadius.circular(10)),
                          child: const KIcon('fire-flame', size: 20, color: Colors.white),
                        ),
                        const SizedBox(width: 10),
                        Text('${ResultScreen.streak}', style: pt(20, 600, P.ink, num: true)),
                        const SizedBox(width: 1),
                        Text('-day streak', style: pt(15, 600, P.ink2)),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: P.orange.withValues(alpha: .16),
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: Text('1 day to badge', style: pt(12, 600, P.goalText)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    _Trail(arrived: arrived),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Clean line art: five orange rings radiating from the top-right corner, plus sparkle dots.
class _RingsPainter extends CustomPainter {
  const _RingsPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final o = Offset(size.width - 10, 4);
    const radii = [34.0, 58.0, 84.0, 112.0, 142.0];
    const alpha = [.5, .38, .27, .18, .1];
    for (var i = 0; i < 5; i++) {
      canvas.drawCircle(
        o,
        radii[i],
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = P.orange.withValues(alpha: alpha[i]),
      );
    }
    final dot = Paint()..color = P.orange.withValues(alpha: .55);
    final dx = size.width - 340;
    for (final (x, y, r) in const [(186.0, 12.0, 2.0), (214.0, 28.0, 1.4), (250.0, 10.0, 1.6), (30.0, 112.0, 1.6)]) {
      canvas.drawCircle(Offset(x + dx, y), r, dot);
    }
  }

  @override
  bool shouldRepaint(_RingsPainter old) => false;
}

/// The week as a straight trail: done days, today (pops in with a pulse), and Sunday's badge.
class _Trail extends StatefulWidget {
  const _Trail({required this.arrived});
  final bool arrived;
  @override
  State<_Trail> createState() => _TrailState();
}

class _TrailState extends State<_Trail> with SingleTickerProviderStateMixin {
  late final AnimationController _a = AnimationController(vsync: this, duration: const Duration(milliseconds: 5100));

  @override
  void didUpdateWidget(_Trail old) {
    super.didUpdateWidget(old);
    if (widget.arrived && !old.arrived) {
      MediaQuery.of(context).disableAnimations ? _a.value = 1 : _a.forward(from: 0);
    } else if (!widget.arrived) {
      _a.value = 0;
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.arrived) _a.value = 1;
  }

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Streak: Monday to today done, Sunday is the 7-day badge',
      child: LayoutBuilder(
        builder: (context, c) {
          final k = c.maxWidth / 316;
          Offset at(double x, double y) => Offset(x * k, y * k);
          return SizedBox(
            height: 64 * k,
            child: AnimatedBuilder(
              animation: _a,
              builder: (context, _) {
                final ms = _a.value * 5100;
                // Today's node pops at 0.7 s, the flame at 0.78 s; the ring pulses three times from 0.9 s.
                double pop(double start) {
                  final x = ((ms - start) / 600).clamp(0.0, 1.0);
                  return x == 0 ? 0 : .4 + .6 * const Cubic(.3, 1.6, .5, 1).transform(x);
                }

                final nodeS = pop(700), flameS = pop(780);
                final ringT = ms < 900 || ms > 900 + 1400 * 3 ? -1.0 : ((ms - 900) % 1400) / 1400;
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(child: CustomPaint(painter: _TrailPainter(k, nodeS, ringT))),
                    // Flame inside today's node.
                    Positioned(
                      left: at(252, 24).dx - 9 * k,
                      top: at(252, 24).dy - 9.5 * k,
                      child: Opacity(
                        opacity: flameS.clamp(0.0, 1.0),
                        child: Transform.scale(
                          scale: flameS,
                          child: KIcon('fire-flame', size: 18 * k, color: Colors.white),
                        ),
                      ),
                    ),
                    // Trophy in Sunday's dashed node.
                    Positioned(
                      left: at(296, 24).dx - 8 * k,
                      top: at(296, 24).dy - 8 * k,
                      child: KIcon('trophy', size: 16 * k, color: P.trophy),
                    ),
                    for (final (i, d) in const ['M', 'T', 'W', 'T', 'F', 'Today', 'S'].indexed)
                      Positioned(
                        left: [20, 66, 112, 158, 204, 252, 296][i] * k - 30,
                        width: 60,
                        top: 46 * k,
                        child: ExcludeSemantics(
                          child: Text(
                            d,
                            textAlign: TextAlign.center,
                            style: pt(11, d == 'Today' ? 700 : 500, d == 'Today' ? P.orangeText : P.ink3),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _TrailPainter extends CustomPainter {
  _TrailPainter(this.k, this.todayScale, this.ringT);
  final double k, todayScale, ringT;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(k);
    const y = 24.0;
    // Remaining path: dotted.
    final dotted = Paint()
      ..color = P.orange.withValues(alpha: .35)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (var x = 252.0; x < 296; x += 7) {
      canvas.drawLine(Offset(x, y), Offset(math.min(x + 2, 296), y), dotted);
    }
    canvas.drawLine(
      const Offset(20, y),
      const Offset(252, y),
      Paint()
        ..color = P.doneLine
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );

    final node = Paint()..color = P.orange;
    final check = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.white
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final x in [20.0, 66.0, 112.0, 158.0, 204.0]) {
      canvas.drawCircle(Offset(x, y), 11, node);
      canvas.drawPath(
        Path()
          ..moveTo(x - 4.5, y + .5)
          ..relativeLineTo(3, 3)
          ..relativeLineTo(6, -6.5),
        check,
      );
    }

    // Today: resting ring, an outward pulse, and the node.
    const today = Offset(252, y);
    if (todayScale > 0) {
      canvas.drawCircle(
        today,
        19 * todayScale.clamp(0.0, 1.0),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = P.orange.withValues(alpha: .45),
      );
      if (ringT >= 0) {
        canvas.drawCircle(
          today,
          19 * (.8 + .8 * ringT),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = P.orange.withValues(alpha: .7 * (1 - ringT)),
        );
      }
      canvas.drawCircle(today, 15 * todayScale, node);
    }

    // Sunday: dashed node for the 7-day badge.
    const sun = Offset(296, y);
    canvas.drawCircle(sun, 12, Paint()..color = Colors.white.withValues(alpha: .6));
    final dash = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = P.nextNode;
    const segs = 12;
    for (var i = 0; i < segs; i++) {
      final a = i / segs * math.pi * 2;
      canvas.drawArc(Rect.fromCircle(center: sun, radius: 12), a, math.pi * 2 / segs / 2, false, dash);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TrailPainter old) => old.todayScale != todayScale || old.ringT != ringT || old.k != k;
}

/// The exercises the patient felt less confident about. "+ Add" opens the bottom sheet
/// to change the list; each row can also be removed directly.
class _ConfidenceList extends StatefulWidget {
  const _ConfidenceList({required this.selected, required this.onAdd, required this.onRemove});
  final Set<String> selected;
  final VoidCallback onAdd;
  final ValueChanged<String> onRemove;
  @override
  State<_ConfidenceList> createState() => _ConfidenceListState();
}

/// Shows the first [_collapsed] rows; "See all" expands the rest and "Show less" folds them again.
class _ConfidenceListState extends State<_ConfidenceList> {
  static const _collapsed = 2;
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final onAdd = widget.onAdd;
    final onRemove = widget.onRemove;
    final all = [
      for (final e in sessionExercises)
        if (widget.selected.contains(e.name)) e,
    ];
    final canFold = all.length > _collapsed;
    final rows = (_expanded || !canFold) ? all : all.take(_collapsed).toList();
    final still = MediaQuery.of(context).disableAnimations;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 8, 8),
      decoration: BoxDecoration(
        color: P.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: P.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text('Felt less confident', style: pt(13, 600, P.ink2)),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(color: P.amberSoft, borderRadius: BorderRadius.circular(6)),
                child: Text('${all.length}', style: pt(11.5, 600, P.amberText, num: true)),
              ),
              const Spacer(),
              // 44 px tall tap area around the 28 px chip.
              Semantics(
                button: true,
                label: 'Add or change exercises',
                child: GestureDetector(
                  onTap: onAdd,
                  behavior: HitTestBehavior.opaque,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: SizedBox(
                      height: 44,
                      child: Center(
                        child: Container(
                          height: 28,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(color: P.accChip, borderRadius: BorderRadius.circular(8)),
                          child: ExcludeSemantics(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const KIcon('plus', size: 14, color: P.acc),
                                const SizedBox(width: 4),
                                Text('Add', style: pt(12.5, 600, P.acc)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (rows.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 2, 6, 6),
              child: Text(
                'Nothing marked. Tap Add if an exercise felt unsure or hard.',
                style: pt(13, 400, P.ink3, height: 1.4),
              ),
            ),
          AnimatedSize(
            duration: still ? Duration.zero : const Duration(milliseconds: 260),
            curve: P.ease,
            alignment: Alignment.topCenter,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final e in rows)
                  SizedBox(
                    height: 40,
                    child: Row(
                      children: [
                        Container(
                          width: 20,
                          height: 20,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: P.amberBox, borderRadius: BorderRadius.circular(6)),
                          child: const Icon(Icons.check_rounded, size: 14, color: Colors.white),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(e.name, style: pt(14, 600, P.ink), overflow: TextOverflow.ellipsis),
                        ),
                        if (e.markedInSet != null) ...[
                          Text('Marked in set ', style: pt(12, 500, P.ink3)),
                          Text('${e.markedInSet}', style: pt(12, 500, P.ink3, num: true)),
                        ] else
                          Text('Added now', style: pt(12, 500, P.ink3)),
                        Semantics(
                          button: true,
                          label: 'Remove ${e.name}',
                          child: GestureDetector(
                            onTap: () => onRemove(e.name),
                            behavior: HitTestBehavior.opaque,
                            child: const MouseRegion(
                              cursor: SystemMouseCursors.click,
                              child: SizedBox(
                                width: 36,
                                height: 40,
                                child: Center(child: KIcon('xmark', size: 16, color: P.ink3)),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          if (canFold)
            Semantics(
              button: true,
              expanded: _expanded,
              label: _expanded ? 'Show fewer exercises' : 'See all ${all.length} exercises',
              child: GestureDetector(
                onTap: () => setState(() => _expanded = !_expanded),
                behavior: HitTestBehavior.opaque,
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: SizedBox(
                    height: 40,
                    child: ExcludeSemantics(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(_expanded ? 'Show less' : 'See all', style: pt(13.5, 600, P.acc)),
                          if (!_expanded) ...[
                            const SizedBox(width: 5),
                            Text('${all.length}', style: pt(13.5, 600, P.acc, num: true)),
                          ],
                          const SizedBox(width: 4),
                          AnimatedRotation(
                            turns: _expanded ? .5 : 0,
                            duration: still ? Duration.zero : const Duration(milliseconds: 260),
                            child: const KIcon('nav-arrow-down', size: 16, color: P.acc),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _NextSession extends StatelessWidget {
  const _NextSession();
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: Row(
      children: [
        const KIcon('clock', size: 18, color: P.acc),
        const SizedBox(width: 10),
        Text('Next session ', style: pt(14, 400, P.ink3)),
        Text('5:00 pm', style: pt(14, 600, P.ink, num: true)),
        const Spacer(),
        GestureDetector(
          onTap: () {},
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text('Remind me', style: pt(13.5, 600, P.acc)),
            ),
          ),
        ),
      ],
    ),
  );
}

class _HomePill extends StatelessWidget {
  const _HomePill({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          height: 46,
          padding: const EdgeInsets.fromLTRB(18, 0, 22, 0),
          decoration: BoxDecoration(color: P.acc, borderRadius: BorderRadius.circular(23)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const KIcon('home-simple', size: 18, color: Colors.white),
              const SizedBox(width: 8),
              Text('Back home', style: pt(15, 600, Colors.white)),
            ],
          ),
        ),
      ),
    ),
  );
}
