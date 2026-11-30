import 'package:flutter/material.dart';
import '../data/demo_data.dart';
import '../theme/tokens.dart';
import 'table_config.dart';
import '../widgets/skeleton.dart';

/// Figma "Summary column" (376 wide): Caseload, divider, RTM cycles.
/// Every bar segment and legend row is a filter toggle for the patient table.
class SummaryColumn extends StatelessWidget {
  const SummaryColumn({super.key});

  static void _apply(TableFilters f) {
    tableFilters.value = f;
    final ctx = patientsSectionKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx, duration: const Duration(milliseconds: 350), curve: Curves.easeOutCubic, alignment: .02);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([tableFilters, scope]),
        builder: (context, _) {
          final f = tableFilters.value;
          int stage(Onboarding o) => patients.where((p) => p.stage == o).length;
          int billing(BillingStatus s) => patients.where((p) => p.status == s).length;
          const onb = [(Onboarding.firstSession, _Dot.fill(K.data)), (Onboarding.signedIn, _Dot.fill(K.dataLight)), (Onboarding.invited, _Dot.ring())];
          const bill = [
            (BillingStatus.readyToBill, _Dot.fill(K.ok)),
            (BillingStatus.onTrack, _Dot.fill(K.data)),
            (BillingStatus.atRisk, _Dot.fill(K.bad)),
            (BillingStatus.notEligible, _Dot.fill(K.notEligible)),
          ];
          final inCycles = bill.fold(0, (a, b) => a + billing(b.$1));
          return Loading(
            when: [FakeLoad.page],
            skeleton: const _Skeleton(),
            child: SizedBox(
            width: 376,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Padding(
                padding: const EdgeInsets.only(left: 28, bottom: 22),
                child: _Card(
                  title: 'Caseload',
                  big: '${stage(Onboarding.firstSession)}',
                  rest: 'of ${patients.length} patients set up',
                  anySelected: f.onboarding.isNotEmpty,
                  items: [
                    for (final (o, dot) in onb)
                      _Item(dot, onboardingLabel(o), stage(o), f.onboarding.contains(o), () => _apply(f.toggleOnboarding(o))),
                  ],
                ),
              ),
              Container(height: 1, color: K.g3),
              Padding(
                padding: const EdgeInsets.only(left: 28, top: 22),
                child: _Card(
                  title: 'RTM cycles',
                  big: '${billing(BillingStatus.readyToBill) + billing(BillingStatus.onTrack)}',
                  rest: 'of $inCycles on track to bill',
                  anySelected: f.status.isNotEmpty,
                  items: [
                    for (final (s, dot) in bill)
                      _Item(dot, statusLabel(s), billing(s), f.status.contains(s), () => _apply(f.toggleStatus(s))),
                  ],
                ),
              ),
            ]),
          ));
        },
      );
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();
  static Widget _card(int rows) => Padding(
        padding: const EdgeInsets.only(left: 28),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Bone(width: 90, height: 16), Bone(width: 140, height: 12)]),
          const SizedBox(height: 18),
          const Bone(height: 14, radius: 7),
          const SizedBox(height: 20),
          for (var i = 0; i < rows; i++) ...[
            Row(children: [
              const Bone(width: 9, height: 9, radius: 5),
              const SizedBox(width: 8),
              Bone(width: 70.0 + (i * 37) % 60, height: 11),
              const Spacer(),
              const Bone(width: 14, height: 11),
            ]),
            const SizedBox(height: 19),
          ],
        ]),
      );
  @override
  Widget build(BuildContext context) => SizedBox(
        width: 376,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _card(3),
          const SizedBox(height: 4),
          Container(height: 1, color: K.g3),
          const SizedBox(height: 22),
          _card(4),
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
      color: color, borderRadius: r, border: ring
          ? Border.all(color: K.ringLine, width: 1.5)
          : K.aa && color == K.dataLight
              ? Border.all(color: K.data, width: 1.5) // light fill gets a 3:1 outline
              : null);
}

class _Item {
  const _Item(this.dot, this.label, this.count, this.selected, this.onTap);
  final _Dot dot;
  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;
}

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.big, required this.rest, required this.items, required this.anySelected});
  final String title, big, rest;
  final List<_Item> items;
  final bool anySelected;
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
        // Segments: flex by count; unselected ones fade while a selection is active.
        SizedBox(
          height: 14,
          child: Row(children: [
            for (final (i, it) in items.where((it) => it.count > 0).indexed) ...[
              if (i > 0) const SizedBox(width: 4),
              Expanded(
                flex: it.count,
                child: _Tap(
                  onTap: it.onTap,
                  tooltip: '${it.label}: ${it.count}',
                  builder: (hover) => AnimatedOpacity(
                    duration: const Duration(milliseconds: 150),
                    opacity: !anySelected || it.selected || hover ? 1 : .3,
                    child: Container(decoration: it.dot.deco(BorderRadius.circular(7))),
                  ),
                ),
              ),
            ],
          ]),
        ),
        const SizedBox(height: 10),
        for (final it in items) _LegendRow(it),
      ]);
}

/// Legend row: hover tint, selected = light-blue box with navy label and a check.
class _LegendRow extends StatelessWidget {
  const _LegendRow(this.it);
  final _Item it;
  @override
  Widget build(BuildContext context) => _Tap(
        onTap: it.onTap,
        // The tint bleeds 8 px past the column so dots and counts stay aligned with the header.
        builder: (hover) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 1),
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned(
              left: -8, right: -8, top: 0, bottom: 0,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                decoration: BoxDecoration(
                  color: it.selected ? K.chipBlue : (hover ? K.g1 : K.g1.withAlpha(0)),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: it.selected ? K.accent : K.accent.withAlpha(0)),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(children: [
                Container(width: 9, height: 9, decoration: it.dot.deco(BorderRadius.circular(5))),
                const SizedBox(width: 8),
                Expanded(child: Text(it.label, style: kt(13.5, it.selected ? 700 : 500, it.selected ? K.navy : K.ink2))),
                Text('${it.count}', style: kt(13.5, 600, it.selected ? K.navy : K.g9, mono: true)),
              ]),
            ),
          ]),
        ),
      );
}

class _Tap extends StatefulWidget {
  const _Tap({required this.onTap, required this.builder, this.tooltip});
  final VoidCallback onTap;
  final Widget Function(bool hover) builder;
  final String? tooltip;
  @override
  State<_Tap> createState() => _TapState();
}

class _TapState extends State<_Tap> {
  bool hover = false;
  @override
  Widget build(BuildContext context) {
    final child = MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => hover = true),
      onExit: (_) => setState(() => hover = false),
      child: GestureDetector(onTap: widget.onTap, behavior: HitTestBehavior.opaque, child: widget.builder(hover)),
    );
    return widget.tooltip == null ? child : Tooltip(message: widget.tooltip!, waitDuration: const Duration(milliseconds: 300), child: child);
  }
}
