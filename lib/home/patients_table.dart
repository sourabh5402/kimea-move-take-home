import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../data/demo_data.dart';
import '../theme/tokens.dart';
import '../widgets/icon.dart';
import 'table_config.dart';
import 'table_options_modal.dart';
import '../widgets/skeleton.dart';
import 'column_legends.dart';

class PatientsSection extends StatefulWidget {
  PatientsSection() : super(key: patientsSectionKey);
  @override
  State<PatientsSection> createState() => _PatientsSectionState();
}

class _PatientsSectionState extends State<PatientsSection> {
  List<String> columns = defaultColumns;
  TableFilters get filters => tableFilters.value;

  @override
  void initState() {
    super.initState();
    tableFilters.addListener(_changed);
    tableFilters.addListener(_fakeFetch);
    scope.addListener(_changed);
  }

  void _fakeFetch() => FakeLoad.run(FakeLoad.table);

  @override
  void dispose() {
    tableFilters.removeListener(_changed);
    tableFilters.removeListener(_fakeFetch);
    scope.removeListener(_changed);
    super.dispose();
  }

  void _changed() => setState(() {});

  Future<void> _openColumns() async {
    final r = await showColumnsModal(context, columns);
    if (r != null) {
      setState(() => columns = r);
      FakeLoad.run(FakeLoad.table);
    }
  }

  Future<void> _openFilters() async {
    final r = await showFiltersModal(context, filters);
    if (r != null) tableFilters.value = r;
  }

  @override
  Widget build(BuildContext context) {
    final rows = patients.where(filters.matches).toList();
    final cols = [for (final id in columns) allColumns.firstWhere((c) => c.id == id)];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        Text('Patients', style: kt(17, 700, K.g9, spacing: -1)),
        const SizedBox(width: 10),
        Text(
          filters.count == 0 ? caseloadPhrase(patients.length) : '${rows.length} of ${patients.length} match',
          style: kt(13, 500, K.g6),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Wrap(spacing: 8, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
            for (final c in filters.chips) _FilterChip(c.$1, onRemove: () => tableFilters.value = c.$2),
            if (filters.count > 1) _ClearAll(onTap: () => tableFilters.value = const TableFilters()),
          ]),
        ),
        const SizedBox(width: 12),
        _Button('view-columns-3', 'Columns', onTap: _openColumns),
        const SizedBox(width: 10),
        _Button('filter', 'Filter', count: filters.count, onTap: _openFilters),
      ]),
      const SizedBox(height: 14),
      LayoutBuilder(builder: (context, c) {
        const fixed = 3 + 41 + 44.0;
        final natural = fixed + cols.fold(0.0, (a, col) => a + col.width);
        final width = natural < c.maxWidth ? c.maxWidth : natural;
        // Spare width is shared across all columns in proportion, so the table fills the sheet.
        final widths = [for (final col in cols) col.width];
        final spare = width - natural, base = widths.fold(0.0, (a, w) => a + w);
        for (var i = 0; i < widths.length; i++) {
          widths[i] += spare * widths[i] / base;
        }
        final table = SizedBox(
          width: width,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _HeaderRow(cols, widths),
            Container(height: 1, color: K.g3),
            Loading(
              when: [FakeLoad.table, FakeLoad.page],
              skeleton: Column(children: [
                for (var i = 0; i < rows.length.clamp(3, 6); i++) ...[
                  _SkeletonRow(cols, widths, i),
                  Container(height: 1, color: K.g2),
                ],
              ]),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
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

class _Button extends StatefulWidget {
  const _Button(this.icon, this.label, {required this.onTap, this.count = 0});
  final String icon, label;
  final VoidCallback onTap;
  final int count;
  @override
  State<_Button> createState() => _ButtonState();
}

class _ButtonState extends State<_Button> {
  bool hover = false;
  String get icon => widget.icon;
  String get label => widget.label;
  int get count => widget.count;
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: widget.onTap,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => hover = true),
          onExit: (_) => setState(() => hover = false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            height: 34,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: hover ? K.g1 : K.g0,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: count > 0 ? K.navy : (hover ? K.g4 : K.g3)),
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

/// Placeholder row: same height and column widths as a patient row; block shapes hint at each cell.
class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow(this.cols, this.widths, this.i);
  final List<ColumnDef> cols;
  final List<double> widths;
  final int i;
  @override
  Widget build(BuildContext context) {
    final vary = [1.0, .8, .9, .7, .85, .75][i % 6];
    Widget cell(String id, double w) => switch (id) {
          'patient' => Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Bone(width: 120 * vary, height: 12),
              const SizedBox(height: 7),
              const Bone(width: 70, height: 9),
            ]),
          'billing' => const Row(children: [Bone(width: 74, height: 26, radius: 13), SizedBox(width: 6), Bone(width: 74, height: 26, radius: 13)]),
          'active' => Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Bone(width: 34, height: 11),
              const SizedBox(height: 7),
              const Bone(width: 130, height: 8, radius: 4),
              const SizedBox(height: 7),
              Bone(width: 70 * vary, height: 9),
            ]),
          'alerts' => const Row(children: [Bone(width: 17, height: 17, radius: 5), SizedBox(width: 10), Bone(width: 17, height: 17, radius: 5)]),
          _ => Align(alignment: Alignment.centerLeft, child: Bone(width: (w - 40).clamp(30, 90) * vary, height: 11)),
        };
    return SizedBox(
      height: 72,
      child: Row(children: [
        const SizedBox(width: 3),
        const Padding(padding: EdgeInsets.only(left: 12, right: 13), child: Bone(width: 16, height: 16, radius: 5)),
        for (final (j, c) in cols.indexed) SizedBox(width: widths[j], child: cell(c.id, widths[j])),
        const SizedBox(width: 44),
      ]),
    );
  }
}

/// Active filter: light-blue box, navy text, × to remove it.
class _FilterChip extends StatefulWidget {
  const _FilterChip(this.label, {required this.onRemove});
  final String label;
  final VoidCallback onRemove;
  @override
  State<_FilterChip> createState() => _FilterChipState();
}

class _FilterChipState extends State<_FilterChip> {
  bool hover = false;
  @override
  Widget build(BuildContext context) => Container(
        height: 28,
        padding: const EdgeInsets.only(left: 10, right: 4),
        decoration: BoxDecoration(
          color: K.chipBlue,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: K.accent),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(widget.label, style: kt(12.5, 600, K.navy)),
          const SizedBox(width: 4),
          Tooltip(
            message: 'Remove filter',
            waitDuration: const Duration(milliseconds: 400),
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              onEnter: (_) => setState(() => hover = true),
              onExit: (_) => setState(() => hover = false),
              child: GestureDetector(
                onTap: widget.onRemove,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 100),
                  width: 20, height: 20,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: hover ? K.accent : K.accent.withAlpha(0),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const KIcon('xmark', size: 13, color: K.navy),
                ),
              ),
            ),
          ),
        ]),
      );
}

class _ClearAll extends StatelessWidget {
  const _ClearAll({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text('Clear all', style: kt(12.5, 700, K.navy, deco: TextDecoration.underline)),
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
        height: 46,
        child: Row(children: [
          const SizedBox(width: 3),
          _checkbox(),
          for (final (i, c) in cols.indexed)
            SizedBox(
              width: widths[i],
              child: Row(children: [
                Flexible(child: Text(c.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: kt(13.5, 600, K.g7))),
                if (c.info) ...[const SizedBox(width: 5), InfoLegend(c.id)],
                const SizedBox(width: 5),
                const KIcon('sort', size: 15, color: K.g5),
                const SizedBox(width: 12),
              ]),
            ),
          const SizedBox(width: 44),
        ]),
      );
}

/// Flagged rows (red bar) get a faint red wash; hover deepens whichever background the row has.
class _PatientRow extends StatefulWidget {
  const _PatientRow(this.p, this.cols, this.widths);
  final Patient p;
  final List<ColumnDef> cols;
  final List<double> widths;
  @override
  State<_PatientRow> createState() => _PatientRowState();
}

class _PatientRowState extends State<_PatientRow> {
  bool hover = false;
  Patient get p => widget.p;

  static const alertBg = Color(0xFFFEF6F4), alertHover = Color(0xFFFCEDE9), hoverBg = Color(0xFFF7F3EB);

  @override
  Widget build(BuildContext context) {
    final alert = p.flagged; // red wash only on rows with the red flag bar
    final bg = hover ? (alert ? alertHover : hoverBg) : (alert ? alertBg : K.g0);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => hover = true),
      onExit: (_) => setState(() => hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        height: 72,
        color: bg,
        child: Row(children: [
          Container(width: 3, color: p.flagged ? K.bad : null),
          _checkbox(),
          for (final (i, c) in widget.cols.indexed) SizedBox(width: widget.widths[i], child: _cell(c.id)),
          SizedBox(
            width: 44,
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                width: 30, height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: hover ? K.g0 : K.g0.withAlpha(0),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: hover ? K.g3 : K.g3.withAlpha(0)),
                ),
                child: KIcon('more-vert', size: 18, color: hover ? K.g9 : K.g6),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _text(String t, {bool mono = false, Color color = K.g9}) =>
      Text(t, maxLines: 1, overflow: TextOverflow.ellipsis, style: mono ? kt(13, 400, color, mono: true) : kt(13.5, 500, color));

  Widget _cell(String id) => switch (id) {
        'patient' => Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(p.name, style: kt(14, 700, K.g9)),
            const SizedBox(height: 2),
            Text(scope.value == 'clinic' ? 'MRN ${p.mrn} · ${physioById(p.pt).name}' : 'MRN ${p.mrn}', style: kt(11.5, 400, K.g6, mono: true)),
          ]),
        'billing' => Row(children: [
            for (final (i, c) in p.cpts.indexed) ...[if (i > 0) const SizedBox(width: 6), CptPill(c)],
          ]),
        'active' => ActiveDays(p),
        'start' => _text(p.start, mono: true),
        'alerts' => Row(children: [
            for (final (i, a) in p.alerts.indexed) ...[
              if (i > 0) const SizedBox(width: 10),
              Tooltip(
                message: alertLabel(a),
                waitDuration: const Duration(milliseconds: 300),
                child: KIcon(alertIcon(a), size: 17, color: alertColor(a)),
              ),
            ],
          ]),
        'mrn' => _text(p.mrn, mono: true),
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
