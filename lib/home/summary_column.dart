import 'package:flutter/material.dart';
import '../theme/tokens.dart';

/// Figma "Summary column" (376 wide): Caseload, divider, RTM cycles.
class SummaryColumn extends StatelessWidget {
  const SummaryColumn({super.key});
  @override
  Widget build(BuildContext context) => SizedBox(
        width: 376,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Padding(
            padding: EdgeInsets.only(left: 28, bottom: 22),
            child: _Card(
              title: 'Caseload', big: '7', rest: 'of 9 patients set up',
              segments: [(264, _Dot.fill(K.data)), (38, _Dot.fill(K.dataLight)), (38, _Dot.ring())],
              items: [
                (_Dot.fill(K.data), 'First Session Complete', '7'),
                (_Dot.fill(K.dataLight), 'Signed in', '1'),
                (_Dot.ring(), 'Invited', '1'),
              ],
            ),
          ),
          Container(height: 1, color: K.g3),
          const Padding(
            padding: EdgeInsets.only(left: 28, top: 22),
            child: _Card(
              title: 'RTM cycles', big: '5', rest: 'of 8 on track to bill',
              segments: [(84, _Dot.fill(K.ok)), (126, _Dot.fill(K.data)), (84, _Dot.fill(K.bad)), (42, _Dot.fill(K.g3))],
              items: [
                (_Dot.fill(K.ok), 'Ready to bill', '2'),
                (_Dot.fill(K.data), 'On track', '3'),
                (_Dot.fill(K.bad), 'At risk', '2'),
                (_Dot.fill(K.g3), 'Not eligible', '1'),
              ],
            ),
          ),
        ]),
      );
}

class _Dot {
  const _Dot.fill(this.color) : ring = false;
  const _Dot.ring()
      : color = K.g0,
        ring = true;
  final Color color;
  final bool ring;
  BoxDecoration deco(BorderRadius r) => BoxDecoration(
      color: color, borderRadius: r, border: ring ? Border.all(color: K.g4, width: 1.5) : null);
}

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.big, required this.rest, required this.segments, required this.items});
  final String title, big, rest;
  final List<(int, _Dot)> segments; // Figma widths; rendered as flex weights
  final List<(_Dot, String, String)> items;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(title, style: kt(17, 700, K.g9, spacing: -1)),
          Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
            Text(big, style: kt(18, 600, K.navy, mono: true)),
            const SizedBox(width: 5),
            Text(rest, style: kt(13.5, 500, K.g6)),
          ]),
        ]),
        const SizedBox(height: 16),
        SizedBox(
          height: 14,
          child: Row(children: [
            for (final (i, s) in segments.indexed) ...[
              if (i > 0) const SizedBox(width: 4),
              Expanded(flex: s.$1, child: Container(decoration: s.$2.deco(BorderRadius.circular(7)))),
            ],
          ]),
        ),
        const SizedBox(height: 16),
        for (final it in items)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Row(children: [
              Container(width: 9, height: 9, decoration: it.$1.deco(BorderRadius.circular(5))),
              const SizedBox(width: 8),
              Expanded(child: Text(it.$2, style: kt(13.5, 500, K.ink2))),
              Text(it.$3, style: kt(13.5, 600, K.g9, mono: true)),
            ]),
          ),
      ]);
}
