import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../widgets/icon.dart';
import 'phone_parts.dart';
import 'phone_tokens.dart';

/// Pain check, the first screen after a session (PRODUCT.md "session-end flow").
/// The question, the scale and Continue sit in the lower half, within thumb reach.
class PainScreen extends StatefulWidget {
  const PainScreen({super.key, required this.score, required this.onScore, required this.onSaved});

  /// Null until the patient picks a number (nothing is preselected).
  final int? score;
  final ValueChanged<int> onScore;
  final VoidCallback onSaved;
  @override
  State<PainScreen> createState() => _PainScreenState();
}

class _PainScreenState extends State<PainScreen> {
  bool _toast = false;
  Timer? _toastTimer;

  /// Tapping Continue before choosing a score explains why it is disabled.
  void _showToast() {
    HapticFeedback.lightImpact();
    _toastTimer?.cancel();
    setState(() => _toast = true);
    _toastTimer = Timer(const Duration(milliseconds: 2600), () {
      if (mounted) setState(() => _toast = false);
    });
  }

  @override
  void didUpdateWidget(PainScreen old) {
    super.didUpdateWidget(old);
    if (widget.score != null && _toast) {
      _toastTimer?.cancel();
      _toast = false;
    }
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.score;
    final t = (v ?? 0) / 10;
    return ColoredBox(
      color: P.cream,
      child: Stack(
        children: [
          // Hero: tint follows the score; face and readout.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: CurvedHero(
              height: 368,
              color: v == null ? P.heroNeutral : painTint(t),
              animate: true,
              child: Stack(
                alignment: Alignment.topCenter,
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: LoopsPainter(const [
                        (40, 70, 120),
                        (360, 300, 140),
                      ], Colors.white.withValues(alpha: .45)),
                    ),
                  ),
                  Positioned(
                    top: 82,
                    child: Container(
                      width: 212,
                      height: 212,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: .5)),
                    ),
                  ),
                  Positioned(
                    top: 104,
                    child: Column(
                      children: [
                        ExcludeSemantics(
                          child: _LiveFace(score: v ?? 0, neutral: v == null),
                        ),
                        const SizedBox(height: 10),
                        Semantics(
                          liveRegion: true,
                          label: v == null ? 'No pain score chosen yet' : 'Pain $v out of 10, ${P.words[v]}',
                          child: ExcludeSemantics(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                if (v == null)
                                  Text('Not chosen yet', style: pt(17, 600, P.ink3, height: 2.2))
                                else ...[
                                  Text('$v', style: pt(34, 600, P.ink, num: true, spacing: -.02, height: 1.1)),
                                  Text('/10', style: pt(16, 500, P.ink3, num: true)),
                                  const SizedBox(width: 10),
                                  Text(P.words[v], style: pt(17, 600, P.ink2)),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Column(
            children: [
              const StatusBar(),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 10, 24, 34),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(child: _SessionChip()),
                      const Spacer(),
                      Text('Any pain during your exercises?', style: pt(25, 700, P.ink, spacing: -.015, height: 1.22)),
                      const SizedBox(height: 6),
                      Text('Tap a number. Your therapist will see it.', style: pt(14.5, 400, P.ink3, height: 1.4)),
                      const SizedBox(height: 22),
                      _Scale(value: v, onTap: widget.onScore),
                      const SizedBox(height: 12),
                      const _Ends(),
                      const SizedBox(height: 26),
                      _ContinueButton(enabled: v != null, onTap: v == null ? _showToast : widget.onSaved),
                    ],
                  ),
                ),
              ),
            ],
          ),
          // Toast at the top, over the hero, so it never covers the scale.
          Positioned(
            left: 24,
            right: 24,
            top: 54,
            child: _Toast(visible: _toast, message: 'Select a pain score to continue'),
          ),
        ],
      ),
    );
  }
}

/// Toast in the phone's system: navy ink, 14 px radius, Aleo, a light-teal info icon.
/// Drops in from the top and fades; ignores taps.
class _Toast extends StatelessWidget {
  const _Toast({required this.visible, required this.message});
  final bool visible;
  final String message;
  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.of(context).disableAnimations;
    final dur = still ? Duration.zero : const Duration(milliseconds: 260);
    return IgnorePointer(
      child: Semantics(
        liveRegion: true,
        label: visible ? message : '',
        child: AnimatedSlide(
          offset: Offset(0, visible ? 0 : -.5),
          duration: dur,
          curve: P.ease,
          child: AnimatedOpacity(
            opacity: visible ? 1 : 0,
            duration: dur,
            child: Container(
              padding: const EdgeInsets.fromLTRB(14, 12, 16, 12),
              decoration: BoxDecoration(
                color: P.ink,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: P.ink.withValues(alpha: .28),
                    offset: const Offset(0, 10),
                    blurRadius: 24,
                    spreadRadius: -10,
                  ),
                ],
              ),
              child: ExcludeSemantics(
                child: Row(
                  children: [
                    const KIcon('info-circle', size: 20, color: P.accL),
                    const SizedBox(width: 10),
                    Expanded(child: Text(message, style: pt(14.5, 600, Colors.white))),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The face eases toward the chosen score and blinks; still when reduced motion is on.
class _LiveFace extends StatefulWidget {
  const _LiveFace({required this.score, this.neutral = false});
  final int score;
  final bool neutral;
  @override
  State<_LiveFace> createState() => _LiveFaceState();
}

class _LiveFaceState extends State<_LiveFace> with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  late double _cur = widget.score / 10;
  double _time = 0;
  bool _still = false;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(
      (e) => setState(() {
        _time = _still ? 0 : e.inMicroseconds / 1e6;
        _cur += (widget.score / 10 - _cur) * (_still ? 1 : .12);
      }),
    )..start();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.of(context).disableAnimations;
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: const Size(172, 172),
      painter: PainFacePainter(_cur, _time, still: _still, neutral: widget.neutral),
    ),
  );
}

class _SessionChip extends StatelessWidget {
  const _SessionChip();
  @override
  Widget build(BuildContext context) => Container(
    height: 32,
    padding: const EdgeInsets.fromLTRB(9, 0, 13, 0),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .85),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: P.ink.withValues(alpha: .05)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const KIcon('check-circle', size: 18, color: P.okGreen),
        const SizedBox(width: 7),
        Text('Afternoon session complete', style: pt(13, 600, P.ink2)),
      ],
    ),
  );
}

/// 0 ("No pain") as a full-width button on top, then 1–10 in a 5 × 2 grid.
/// The selected number fills with its spectrum colour and gets a cream gap plus
/// a concentric ring in the same colour.
class _Scale extends StatelessWidget {
  const _Scale({required this.value, required this.onTap});
  final int? value;
  final ValueChanged<int> onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Pain score',
    child: Column(
      children: [
        // 0 spans the middle three columns of the grid below, centred.
        LayoutBuilder(
          builder: (context, c) {
            final cell = (c.maxWidth - 4 * 10) / 5;
            return Center(
              child: SizedBox(
                width: cell * 3 + 2 * 10,
                child: _ScaleButton(n: 0, caption: 'No pain', on: value == 0, onTap: () => onTap(0)),
              ),
            );
          },
        ),
        const SizedBox(height: 10),
        for (final row in [
          [1, 2, 3, 4, 5],
          [6, 7, 8, 9, 10],
        ]) ...[
          if (row.first == 6) const SizedBox(height: 10),
          Row(
            children: [
              for (final n in row) ...[
                if (n != row.first) const SizedBox(width: 10),
                Expanded(
                  child: _ScaleButton(n: n, on: n == value, onTap: () => onTap(n)),
                ),
              ],
            ],
          ),
        ],
      ],
    ),
  );
}

class _ScaleButton extends StatelessWidget {
  const _ScaleButton({required this.n, required this.on, required this.onTap, this.caption});
  final int n;

  /// Small word beside the number (used by 0: "No pain"). The number stays the hero.
  final String? caption;
  final bool on;
  final VoidCallback onTap;

  /// Button radius, and the ring drawn outside it. The ring's radius is the
  /// button's radius plus its offset, so both corners share one centre.
  static const radius = 16.0, gap = 2.5, ring = 2.0;

  @override
  Widget build(BuildContext context) {
    final c = P.spectrum[n];
    const out = gap + ring;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: on,
      button: true,
      label: caption == null ? '$n' : '$n, $caption',
      child: GestureDetector(
        onTap: onTap,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: -out,
                top: -out,
                right: -out,
                bottom: -out,
                child: AnimatedOpacity(
                  opacity: on ? 1 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(radius + out),
                      border: Border.all(color: c, width: ring),
                    ),
                  ),
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 60,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: on ? c : P.card,
                  borderRadius: BorderRadius.circular(radius),
                  border: on ? null : Border.all(color: P.line2),
                  boxShadow: on ? null : [BoxShadow(color: P.ink.withValues(alpha: .04), offset: const Offset(0, 1))],
                ),
                child: ExcludeSemantics(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '$n',
                        style: pt(
                          caption != null ? 24 : 17,
                          caption != null ? 600 : 500,
                          on ? painOn(n) : P.ink,
                          num: true,
                        ),
                      ),
                      if (caption != null) ...[
                        const SizedBox(width: 8),
                        Text(caption!, style: pt(13, 500, on ? painOn(n).withValues(alpha: .85) : P.ink3)),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Ends extends StatelessWidget {
  const _Ends();
  Widget _end(String n, String word, Color fg, Color bg) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(5)),
        child: Text(n, style: pt(11.5, 600, fg, num: true)),
      ),
      const SizedBox(width: 6),
      Text(word, style: pt(12.5, 600, P.ink2)),
    ],
  );
  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [_end('1', 'Very mild', P.loText, P.loBg), _end('10', 'Worst pain', P.hiText, P.hiBg)],
  );
}

/// Continue: a plain full-width button with a medium radius (replaced the slider 11/30/2026).
class _ContinueButton extends StatelessWidget {
  const _ContinueButton({required this.enabled, required this.onTap});

  /// Looks disabled until a pain score (0–10) is chosen, but still
  /// takes taps so it can explain itself with a toast.
  final bool enabled;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final fg = enabled ? Colors.white : P.ink3;
    return Semantics(
      hint: enabled ? null : 'Select a pain score first',
      child: SizedBox(
        height: 56,
        child: FilledButton(
          onPressed: onTap,
          style: FilledButton.styleFrom(
            backgroundColor: enabled ? P.acc : P.disabledFill,
            foregroundColor: fg,
            overlayColor: enabled ? null : Colors.transparent,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Continue', style: pt(16.5, 600, fg)),
              const SizedBox(width: 8),
              KIcon('arrow-right', size: 20, color: fg),
            ],
          ),
        ),
      ),
    );
  }
}
