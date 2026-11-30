import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../data/demo_data.dart';
import '../theme/tokens.dart';
import '../widgets/icon.dart';
import 'table_config.dart';
import 'table_options_modal.dart';

class PatientsSection extends StatefulWidget {
  const PatientsSection({super.key});
  @override
  State<PatientsSection> createState() => _PatientsSectionState();
}

class _PatientsSectionState extends State<PatientsSection> {
  List<String> columns = defaultColumns;
  TableFilters filters = const TableFilters();

  Future<void> _open(OptionsTab tab) async {
    final r = await showTableOptions(context, tab: tab, columns: columns, filters: filters);
    if (r != null) setState(() { columns = r.$1; filters = r.$2; });
  }

  @override
  Widget build(BuildContext context) {
    final rows = patients.where(filters.matches).toList();
    final cols = [for (final id in columns) allColumns.firstWhere((c) => c.id == id)];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Text('Patients', style: kt(17, 700, K.g9, spacing: -1)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            filters.count == 0 ? '${patients.length} in your caseload' : '${rows.length} of ${patients.length} match filters',
            style: kt(13, 500, K.g6),
          ),
        ),
        _Button('view-columns-3', 'Columns', onTap: () => _open(OptionsTab.columns)),
        const SizedBox(width: 10),
        _Button('filter', 'Filter', count: filters.count, onTap: () => _open(OptionsTab.filters)),
      ]),
      const SizedBox(height: 14),
      LayoutBuilder(builder: (context, c) {
        const fixed = 3 + 41 + 44.0;
        final natural = fixed + cols.fold(0.0, (a, col) => a + col.width);
        final width = natural < c.maxWidth ? c.maxWidth : natural;
        // Spare width goes to the last column, as the Figma table does with Alerts.
        final widths = [for (final col in cols) col.width];
        if (widths.isNotEmpty) widths[widths.length - 1] += width - natural;
        final table = SizedBox(
          width: width,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _HeaderRow(cols, widths),
            Container(height: 1, color: K.g3),
            for (final p in rows) ...[
              _PatientRow(p, cols, widths),
              Container(height: 1, color: K.g2),
            ],
            if (rows.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Text('No patients match these filters.', textAlign: TextAlign.center, style: kt(13.5, 500, K.g6)),
              ),
          ]),
        );
        return natural <= c.maxWidth
            ? table
            : Scrollbar(child: SingleChildScrollView(scrollDirection: Axis.horizontal, child: table));
      }),
    ]);
  }
}

class _Button extends StatelessWidget {
  const _Button(this.icon, this.label, {required this.onTap, this.count = 0});
  final String icon, label;
  final VoidCallback onTap;
  final int count;
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Container(
            height: 34,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: K.g0,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: count > 0 ? K.navy : K.g3),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              KIcon(icon, size: 16, color: K.g7),
              const SizedBox(width: 8),
              Text(label, style: kt(13.5, 600, K.g7)),
              if (count > 0) ...[
                const SizedBox(width: 8),
                Container(
                  height: 18,
                  constraints: const BoxConstraints(minWidth: 18),
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: K.navy, borderRadius: BorderRadius.circular(9)),
                  child: Text('$count', style: kt(11, 600, K.g0, mono: true)),
                ),
              ],
            ]),
          ),
        ),
      );
}

Widget _checkbox() => Padding(
      padding: const EdgeInsets.only(left: 12, right: 13),
      child: Container(
        width: 16, height: 16,
        decoration: BoxDecoration(color: K.g0, borderRadius: BorderRadius.circular(5), border: Border.all(color: K.g4, width: 1.5)),
      ),
    );

class _HeaderRow extends StatelessWidget {
  const _HeaderRow(this.cols, this.widths);
  final List<ColumnDef> cols;
  final List<double> widths;
  @override
  Widget build(BuildContext context) => SizedBox(
        height: 40,
        child: Row(children: [
          const SizedBox(width: 3),
          _checkbox(),
          for (final (i, c) in cols.indexed)
            SizedBox(
              width: widths[i],
              child: Row(children: [
                Flexible(child: Text(c.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: kt(12, 600, K.g6))),
                if (c.info) ...[const SizedBox(width: 5), const KIcon('info-circle', size: 13, color: K.g6)],
                const SizedBox(width: 5),
                const KIcon('sort', size: 13, color: K.g5),
                const SizedBox(width: 12),
              ]),
            ),
          const SizedBox(width: 44),
        ]),
      );
}

class _PatientRow extends StatelessWidget {
  const _PatientRow(this.p, this.cols, this.widths);
  final Patient p;
  final List<ColumnDef> cols;
  final List<double> widths;
  @override
  Widget build(BuildContext context) => SizedBox(
        height: 72,
        child: Row(children: [
          Container(width: 3, color: p.flagged ? K.bad : null),
          _checkbox(),
          for (final (i, c) in cols.indexed) SizedBox(width: widths[i], child: _cell(c.id)),
          const SizedBox(width: 44, child: Center(child: KIcon('more-vert', size: 18, color: K.g6))),
        ]),
      );

  Widget _text(String t, {bool mono = false, Color color = K.g9}) =>
      Text(t, maxLines: 1, overflow: TextOverflow.ellipsis, style: mono ? kt(13, 400, color, mono: true) : kt(13.5, 500, color));

  Widget _cell(String id) => switch (id) {
        'patient' => Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(p.name, style: kt(14, 700, K.g9)),
            const SizedBox(height: 2),
            Text('MRN ${p.mrn}', style: kt(11.5, 400, K.g6, mono: true)),
          ]),
        'billing' => Row(children: [
            for (final (i, c) in p.cpts.indexed) ...[if (i > 0) const SizedBox(width: 6), CptPill(c)],
          ]),
        'active' => ActiveDays(p),
        'start' => _text(p.start, mono: true),
        'alerts' => Row(children: [
            for (final (i, a) in p.alerts.indexed) ...[
              if (i > 0) const SizedBox(width: 10),
              KIcon(alertIcon(a), size: 17, color: switch (a) {
                Alert.missedSession || Alert.pain || Alert.mood => K.bad,
                _ => K.data,
              }),
            ],
          ]),
        'mrn' => _text(p.mrn, mono: true),
        'first' => _text(p.firstName),
        'last' => _text(p.lastName),
        'onboard' => _text(p.onboarded, mono: true),
        'billed' => _text(p.lastBilled ?? '—', mono: true, color: p.lastBilled == null ? K.g5 : K.g9),
        'status' => _text(statusLabel(p.status)),
        'end' => _text(p.cycleEnd, mono: true),
        'pain' => _text(p.alerts.contains(Alert.pain) ? '8 / 10' : '3 / 10', mono: true),
        'adherence' => _text('${(p.active * 100 / (p.elapsed == 0 ? 1 : p.elapsed)).round().clamp(0, 100)}%', mono: true),
        _ => _text('—', color: K.g5),
      };
}

/// CPT pill: 28 high, radius 14, padding 10/12, 15px status glyph, Fira 13/500 (scaled up from Figma's 24px).
class CptPill extends StatelessWidget {
  const CptPill(this.cpt, {super.key});
  final Cpt cpt;
  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (cpt.state) {
      CptState.progress => (K.sand, K.brown),
      CptState.atRisk => (K.badSoft, K.bad),
      CptState.done => (K.okSoft, K.ok),
      CptState.notStarted || CptState.notEligible || CptState.billed => (K.g1, K.g6),
    };
    final glyph = switch (cpt.state) {
      CptState.done => KIcon('check-circle', size: 15, color: fg),
      CptState.notEligible => KIcon('xmark-circle', size: 15, color: fg),
      CptState.billed => KIcon('page', size: 15, color: fg),
      _ => CustomPaint(size: const Size(15, 15), painter: _Ring(fg, cpt.fraction)),
    };
    return Container(
      height: 28,
      padding: const EdgeInsets.only(left: 9, right: 11),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: cpt.state == CptState.notStarted ? Border.all(color: K.g3) : null,
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        glyph,
        const SizedBox(width: 6),
        Text(cpt.code,
            style: kt(13, 500, fg, mono: true,
                deco: cpt.state == CptState.notEligible ? TextDecoration.lineThrough : null)),
      ]),
    );
  }
}

class _Ring extends CustomPainter {
  _Ring(this.color, this.fraction);
  final Color color;
  final double fraction;
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    const r = 5.4;
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(c, r, p..color = color.withAlpha(0x47));
    canvas.drawArc(Rect.fromCircle(center: c, radius: r), -math.pi / 2, 2 * math.pi * fraction, false,
        p..color = color..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(_Ring old) => old.color != color || old.fraction != fraction;
}

/// Count, 130px benchmark bar (30-day cycle, 16-day target marker), note.
class ActiveDays extends StatelessWidget {
  const ActiveDays(this.p, {super.key});
  final Patient p;
  static const w = 130.0;
  @override
  Widget build(BuildContext context) => Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
          Text('${p.active}/${p.elapsed}', style: kt(13.5, 600, K.g9, mono: true)),
          if (p.inlineNote != null) ...[const SizedBox(width: 6), Text(p.inlineNote!, style: kt(12, 500, K.g6))],
        ]),
        const SizedBox(height: 4),
        SizedBox(
          width: w, height: 14,
          child: Stack(children: [
            _seg(w, K.g2),
            _seg(w * p.elapsed / 30, p.ended ? K.g3 : K.peach),
            if (p.active > 0) _seg(w * p.active / 30, K.data),
            Positioned(left: 68, top: 0, child: Container(width: 3, height: 14,
                decoration: BoxDecoration(color: K.shell, borderRadius: BorderRadius.circular(2)))),
          ]),
        ),
        if (p.note != null) ...[
          const SizedBox(height: 4),
          Text(p.note!, style: kt(11.5, 450, K.g6, mono: true)),
        ],
      ]);

  static Widget _seg(double width, Color c) => Positioned(left: 0, top: 3,
      child: Container(width: width, height: 8, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(4))));
}
