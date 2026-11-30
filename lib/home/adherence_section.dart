import 'package:flutter/material.dart';
import '../data/demo_data.dart';
import '../theme/tokens.dart';
import '../widgets/icon.dart';

/// Adherence: chart column (flexible, grows with the window) + Lowest adherence list (210), gap 36, right pad 32.
class AdherenceSection extends StatelessWidget {
  const AdherenceSection({super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 32),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text('Adherence', style: kt(17, 700, K.g9, spacing: -1)),
                const SizedBox(width: 24),
                const RangeDropdown(),
              ]),
              const SizedBox(height: 16),
              const _Headline(),
              const SizedBox(height: 14),
              const SizedBox(height: 330, child: _Chart()),
            ]),
          ),
          const SizedBox(width: 36),
          const _LowestList(),
        ]),
      );
}

class RangeDropdown extends StatelessWidget {
  const RangeDropdown({super.key});
  @override
  Widget build(BuildContext context) => Container(
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
            color: K.g0, borderRadius: BorderRadius.circular(12), border: Border.all(color: K.g3)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text('Last 7 days', style: kt(13, 600, K.g9)),
          const SizedBox(width: 8),
          const KIcon('nav-arrow-down', size: 14, color: K.g9),
        ]),
      );
}

class _Headline extends StatelessWidget {
  const _Headline();
  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Sessions completed', style: kt(13, 500, K.g6)),
            const SizedBox(height: 4),
            Row(children: [
              Text('78%', style: kt(32, 450, K.g9, mono: true, spacing: -4)),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(color: K.badSoft, borderRadius: BorderRadius.circular(999)),
                child: Row(children: [
                  const KIcon('graph-down', size: 16, color: K.bad),
                  const SizedBox(width: 4),
                  Text('4%', style: kt(12.5, 600, K.bad, mono: true)),
                ]),
              ),
            ]),
          ]),
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(children: [
              _legend(K.data, 'Completed'),
              const SizedBox(width: 18),
              _legend(K.dataLight, 'Missed'),
            ]),
          ),
        ],
      );

  static Widget _legend(Color c, String label) => Row(children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
        const SizedBox(width: 7),
        Text(label, style: kt(13, 500, K.g7)),
      ]);
}

/// Stacked columns. Plot is 300px tall for 8 sessions; bars share the width on an even pitch.
class _Chart extends StatelessWidget {
  const _Chart();
  static const plotH = 300.0, maxV = 8, left = 30.0;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        final pitch = (c.maxWidth - left) / adherenceDays.length;
        final barW = (pitch * .62).clamp(28.0, 52.0);
        final children = <Widget>[];
        for (var v = 0; v <= maxV; v += 2) {
          final y = plotH - v / maxV * plotH;
          children.add(Positioned(left: left, right: 0, top: y, child: Container(height: 1, color: K.g2)));
          children.add(Positioned(left: 8, top: y - 8, child: Text('$v', style: kt(11, 400, K.g6, mono: true))));
        }
        for (final (i, d) in adherenceDays.indexed) {
          final cx = left + pitch * (i + .5);
          final total = d.$2 / maxV * plotH, done = d.$3 / maxV * plotH;
          children.add(Positioned(
            left: cx - barW / 2, top: plotH - total, width: barW, height: total,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Container(
                color: K.dataLight,
                alignment: Alignment.bottomCenter,
                child: Container(height: done, color: K.data),
              ),
            ),
          ));
          children.add(Positioned(
            left: cx - pitch / 2, top: plotH + 10, width: pitch,
            child: Text(d.$1, textAlign: TextAlign.center, style: kt(12.5, 500, K.g6)),
          ));
        }
        return Stack(clipBehavior: Clip.none, children: children);
      });
}

class _LowestList extends StatelessWidget {
  const _LowestList();
  @override
  Widget build(BuildContext context) => SizedBox(
        width: 210,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Lowest adherence', style: kt(12.5, 600, K.g6)),
              Text('See all', style: kt(12.5, 700, K.navy, deco: TextDecoration.underline)),
            ]),
          ),
          for (final (i, r) in lowestAdherence.indexed) ...[
            if (i > 0) Container(height: 1, color: K.g2),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Row(children: [
                Expanded(child: Text(r.$1, style: kt(13.5, 500, K.g9))),
                const SizedBox(width: 8),
                SizedBox(width: 44, child: Text(r.$2, textAlign: TextAlign.right, style: kt(13, 600, K.g9, mono: true))),
                const SizedBox(width: 8),
                SizedBox(width: 40, child: Text(r.$3, textAlign: TextAlign.right, style: kt(12, 400, K.g6, mono: true))),
              ]),
            ),
          ],
        ]),
      );
}
