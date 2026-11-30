import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Fake latency so filter, column and scope changes feel like real fetches.
/// Each call picks a random duration, so it never feels the same twice.
class FakeLoad {
  FakeLoad._();
  static final table = ValueNotifier(false); // filters, columns
  static final page = ValueNotifier(false); // scope switch: whole dashboard
  static final _rng = math.Random();
  static final _tokens = <ValueNotifier<bool>, int>{};

  static void run(ValueNotifier<bool> n, {int minMs = 350, int maxMs = 1100}) {
    final token = (_tokens[n] ?? 0) + 1;
    _tokens[n] = token;
    n.value = true;
    Future.delayed(Duration(milliseconds: minMs + _rng.nextInt(maxMs - minMs)), () {
      if (_tokens[n] == token) n.value = false;
    });
  }
}

const _bone = Color(0xFFECE6DA);

/// Sweeps a soft highlight across its [Bone] children.
class Shimmer extends StatefulWidget {
  const Shimmer({super.key, required this.child});
  final Widget child;
  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300))..repeat();
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: c,
        builder: (context, child) => ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (r) {
            final x = -1.0 + 3 * c.value;
            return LinearGradient(
              begin: Alignment(x - 1, 0),
              end: Alignment(x, 0),
              colors: const [_bone, Color(0xFFFAF7F2), _bone],
              stops: const [0, .5, 1],
            ).createShader(r);
          },
          child: child,
        ),
        child: widget.child,
      );
}

/// One grey placeholder block.
class Bone extends StatelessWidget {
  const Bone({super.key, this.width, required this.height, this.radius = 6});
  final double? width;
  final double height, radius;
  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(color: _bone, borderRadius: BorderRadius.circular(radius)),
      );
}

/// Cross-fades between the real content and its skeleton.
class Loading extends StatelessWidget {
  const Loading({super.key, required this.when, required this.skeleton, required this.child});
  final List<ValueListenable<bool>> when; // busy while any is true
  final Widget skeleton, child;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge(when),
        builder: (context, _) => AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          layoutBuilder: (cur, prev) => Stack(alignment: Alignment.topLeft, children: [...prev, ?cur]),
          child: when.any((w) => w.value) ? KeyedSubtree(key: const ValueKey('skeleton'), child: Shimmer(child: skeleton)) : KeyedSubtree(key: const ValueKey('content'), child: child),
        ),
      );
}
