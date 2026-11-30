import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../data/demo_data.dart';
import '../theme/tokens.dart';
import '../widgets/dropdown.dart';
import '../widgets/icon.dart';
import '../widgets/skeleton.dart';

/// Adherence: title + range dropdown across the top, then
/// chart column (flex 61) and Lowest adherence list (flex 39), gap 36, right pad 32.
class AdherenceSection extends StatefulWidget {
  const AdherenceSection({super.key});
  @override
  State<AdherenceSection> createState() => _AdherenceSectionState();
}

class _AdherenceSectionState extends State<AdherenceSection> {
  AdhRange range = AdhRange.week;

  @override
  void initState() {
    super.initState();
    scope.addListener(_changed);
  }

  @override
  void dispose() {
    scope.removeListener(_changed);
    super.dispose();
  }

  void _changed() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final series = adherenceSeries(range);
    final assigned = series.fold(0, (a, b) => a + b.$2), done = series.fold(0, (a, b) => a + b.$3);
    final pct = assigned == 0 ? 0 : (done * 100 / assigned).round();
    final delta = adherenceDelta(range);
    return Padding(
      padding: const EdgeInsets.only(right: 32),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text('Adherence', style: kt(17, 700, K.g9, spacing: -1)),
          const SizedBox(width: 24),
          KDropdown<AdhRange>(
              value: range, options: AdhRange.values, label: rangeLabel, icon: 'calendar',
              onChanged: (v) => setState(() => range = v)),
        ]),
        const SizedBox(height: 18),
        Loading(
          when: [FakeLoad.page],
          skeleton: const _Skeleton(),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              flex: 61,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _Headline(pct: pct, delta: delta),
                const SizedBox(height: 18),
                SizedBox(height: 300, child: _Chart(series, range)),
              ]),
            ),
            const SizedBox(width: 36),
            Expanded(flex: 39, child: _LowestList(lowestAdherence)),
          ]),
        ),
      ]),
    );
  }
}

class _Headline extends StatelessWidget {
  const _Headline({required this.pct, required this.delta});
  final int pct, delta;
  @override
  Widget build(BuildContext context) {
    final down = delta < 0;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Sessions completed', style: kt(13, 500, K.g6)),
          const SizedBox(height: 4),
          Row(children: [
            Text('$pct%', style: kt(32, 560, K.g9, mono: true, spacing: -4)),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(color: down ? K.badSoft : K.okSoft, borderRadius: BorderRadius.circular(999)),
              child: Row(children: [
                KIcon(down ? 'graph-down' : 'graph-up', size: 16, color: down ? K.bad : K.ok),
                const SizedBox(width: 4),
                Text('${delta.abs()}%', style: kt(12.5, 600, down ? K.bad : K.ok, mono: true)),
              ]),
            ),
          ]),
        ]),
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(children: [
            _legend(K.data, 'Completed'),
            const SizedBox(width: 18),
            _legend(K.dataLight, 'Missed', outline: true),
          ]),
        ),
      ],
    );
  }

  static Widget _legend(Color c, String label, {bool outline = false}) => Row(children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: c, shape: BoxShape.circle, border: outline && K.aa ? Border.all(color: K.data, width: 1.5) : null)),
        const SizedBox(width: 7),
        Text(label, style: kt(13, 500, K.g7)),
      ]);
}

/// Stacked bars (fl_chart): completed at the bottom, missed on top. Hover shows "5 of 8 completed".
class _Chart extends StatelessWidget {
  const _Chart(this.series, this.range);
  final List<(String, int, int)> series;
  final AdhRange range;

  @override
  Widget build(BuildContext context) {
    final maxAssigned = series.fold(1, (a, b) => b.$2 > a ? b.$2 : a);
    final step = maxAssigned <= 4 ? 1.0 : maxAssigned <= 10 ? 2.0 : maxAssigned <= 25 ? 5.0 : 10.0;
    final maxY = (maxAssigned / step).ceil() * step;
    final dense = series.length > 10;
    return LayoutBuilder(builder: (context, c) {
      final pitch = (c.maxWidth - 30) / series.length;
      final barW = (pitch * (dense ? .6 : .56)).clamp(4.0, 44.0);
      return BarChart(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        BarChartData(
          maxY: maxY,
          alignment: BarChartAlignment.spaceAround,
          borderData: FlBorderData(show: false),
          gridData: FlGridData(
            drawVerticalLine: false,
            horizontalInterval: step,
            getDrawingHorizontalLine: (_) => const FlLine(color: K.g2, strokeWidth: 1),
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                interval: step,
                getTitlesWidget: (v, meta) => SideTitleWidget(
                  meta: meta,
                  space: 10,
                  child: Text(v.toInt().toString(), style: kt(11, 400, K.g6, mono: true)),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                getTitlesWidget: (v, meta) {
                  final i = v.toInt();
                  final show = !dense || i % 5 == 4 || i == 0;
                  final last = i == series.length - 1;
                  return SideTitleWidget(
                    meta: meta,
                    space: 10,
                    child: Text(show ? (dense && last ? 'Today' : series[i].$1) : '',
                        style: kt(12.5, last && range != AdhRange.today ? 700 : 500, last && range != AdhRange.today ? K.g9 : K.g6)),
                  );
                },
              ),
            ),
          ),
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => K.shell,
              tooltipBorderRadius: BorderRadius.circular(10),
              tooltipPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              tooltipMargin: 8,
              fitInsideHorizontally: true,
              getTooltipItem: (g, _, _, _) {
                final d = series[g.x];
                return BarTooltipItem(
                  '${dense && g.x == series.length - 1 ? 'Today' : d.$1}\n',
                  kt(12, 500, K.shellTx),
                  children: [TextSpan(text: '${d.$3} of ${d.$2} completed', style: kt(12.5, 600, K.g0))],
                );
              },
            ),
          ),
          barGroups: [
            for (final (i, d) in series.indexed)
              BarChartGroupData(x: i, barRods: [
                BarChartRodData(
                  toY: d.$2.toDouble(),
                  width: barW,
                  color: K.dataLight,
                  borderSide: K.aa ? const BorderSide(color: K.data, width: 1.5) : BorderSide.none, // outline keeps 'missed' at 3:1
                  borderRadius: BorderRadius.circular(dense ? 3 : 8),
                  rodStackItems: [
                    BarChartRodStackItem(0, d.$3.toDouble(), K.data),
                    BarChartRodStackItem(d.$3.toDouble(), d.$2.toDouble(), K.dataLight),
                  ],
                ),
              ]),
          ],
        ),
      );
    });
  }
}

/// Lowest adherence: name, a short bar, % and completed/assigned.
class _LowestList extends StatelessWidget {
  const _LowestList(this.rows);
  final List<(String, String, String)> rows;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Lowest adherence', style: kt(13, 600, K.g6)),
            Text('See all', style: kt(13, 700, K.navy, deco: TextDecoration.underline)),
          ]),
        ),
        for (final (i, r) in rows.indexed) ...[
          if (i > 0) Container(height: 1, color: K.g2),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(children: [
              Expanded(child: Text(r.$1, maxLines: 1, overflow: TextOverflow.ellipsis, style: kt(14, 500, K.g9))),
              const SizedBox(width: 12),
              _MiniBar(int.parse(r.$2.replaceAll('%', '')) / 100),
              const SizedBox(width: 12),
              SizedBox(width: 40, child: Text(r.$2, textAlign: TextAlign.right, style: kt(13.5, 600, K.g9, mono: true))),
              const SizedBox(width: 10),
              SizedBox(width: 36, child: Text(r.$3, textAlign: TextAlign.right, style: kt(12, 400, K.g6, mono: true))),
            ]),
          ),
        ],
      ]);
}

class _MiniBar extends StatelessWidget {
  const _MiniBar(this.v);
  final double v;
  @override
  Widget build(BuildContext context) => Container(
        width: 44, height: 6,
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(color: K.g2, borderRadius: BorderRadius.circular(3)),
        child: FractionallySizedBox(
          widthFactor: v.clamp(.04, 1.0),
          child: Container(decoration: BoxDecoration(color: K.data, borderRadius: BorderRadius.circular(3))),
        ),
      );
}

/// Same footprint as headline + chart + Lowest list, in grey blocks.
class _Skeleton extends StatelessWidget {
  const _Skeleton();
  @override
  Widget build(BuildContext context) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          flex: 61,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Bone(width: 130, height: 12),
            const SizedBox(height: 10),
            const Bone(width: 110, height: 32, radius: 8),
            const SizedBox(height: 22),
            SizedBox(
              height: 296,
              child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                const SizedBox(width: 30),
                for (final h in const [.55, .45, .85, .7, .6, .75, .9])
                  Expanded(child: Align(alignment: Alignment.bottomCenter, child: FractionallySizedBox(heightFactor: h * .88, child: const Bone(width: 32, height: double.infinity, radius: 8)))),
              ]),
            ),
          ]),
        ),
        const SizedBox(width: 36),
        Expanded(
          flex: 39,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Bone(width: 120, height: 11),
            const SizedBox(height: 18),
            for (final w in const [.7, .55, .62, .5, .66, .58]) ...[
              FractionallySizedBox(widthFactor: w, child: const Bone(height: 12)),
              const SizedBox(height: 25),
            ],
          ]),
        ),
      ]);
}
