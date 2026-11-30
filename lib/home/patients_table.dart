import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../data/demo_data.dart';
import '../theme/tokens.dart';
import '../widgets/icon.dart';

// Column widths from Figma "Header row": stripe 3, select 41, patient 200, billing 270,
// active days 190, cycle start 150, alerts fill, more 44.
const _wPatient = 200.0, _wBilling = 270.0, _wActive = 190.0, _wStart = 150.0, _wMore = 44.0;

class PatientsSection extends StatelessWidget {
  const PatientsSection({super.key});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Text('Patients', style: kt(17, 700, K.g9, spacing: -1)),
          const SizedBox(width: 10),
          Expanded(child: Text('${patients.length} in your caseload', style: kt(13, 500, K.g6))),
          const _Button('view-columns-3', 'Columns'),
          const SizedBox(width: 10),
          const _Button('filter', 'Filter'),
        ]),
        const SizedBox(height: 14),
        const _HeaderRow(),
        Container(height: 1, color: K.g3),
        for (final p in patients) ...[
          _PatientRow(p),
          Container(height: 1, color: K.g2),
        ],
      ]);
}

class _Button extends StatelessWidget {
  const _Button(this.icon, this.label);
  final String icon, label;
  @override
  Widget build(BuildContext context) => Container(
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(color: K.g0, borderRadius: BorderRadius.circular(12), border: Border.all(color: K.g3)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          KIcon(icon, size: 16, color: K.g7),
          const SizedBox(width: 8),
          Text(label, style: kt(13.5, 600, K.g7)),
        ]),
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
  const _HeaderRow();
  static Widget _th(String label, {bool info = false}) => Row(children: [
        Text(label, style: kt(12, 600, K.g6)),
        if (info) ...[const SizedBox(width: 5), const KIcon('info-circle', size: 13, color: K.g6)],
        const SizedBox(width: 5),
        const KIcon('sort', size: 13, color: K.g5),
      ]);
  @override
  Widget build(BuildContext context) => SizedBox(
        height: 40,
        child: Row(children: [
          const SizedBox(width: 3),
          _checkbox(),
          SizedBox(width: _wPatient, child: _th('Patient')),
          SizedBox(width: _wBilling, child: _th('Billing (CPT)', info: true)),
          SizedBox(width: _wActive, child: _th('Active days in cycle')),
          SizedBox(width: _wStart, child: _th('Cycle start')),
          Expanded(child: _th('Alerts', info: true)),
          const SizedBox(width: _wMore),
        ]),
      );
}

class _PatientRow extends StatelessWidget {
  const _PatientRow(this.p);
  final Patient p;
  @override
  Widget build(BuildContext context) => SizedBox(
        height: 72,
        child: Row(children: [
          Container(width: 3, color: p.flagged ? K.bad : null),
          _checkbox(),
          SizedBox(
            width: _wPatient,
            child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.name, style: kt(14, 700, K.g9)),
              const SizedBox(height: 2),
              Text('MRN ${p.mrn}', style: kt(11.5, 400, K.g6, mono: true)),
            ]),
          ),
          SizedBox(
            width: _wBilling,
            child: Row(children: [
              for (final (i, c) in p.cpts.indexed) ...[if (i > 0) const SizedBox(width: 5), CptPill(c)],
            ]),
          ),
          SizedBox(width: _wActive, child: ActiveDays(p)),
          SizedBox(width: _wStart, child: Text(p.start, style: kt(13, 400, K.g9, mono: true))),
          Expanded(
            child: Row(children: [
              for (final (i, a) in p.alerts.indexed) ...[if (i > 0) const SizedBox(width: 10), _alertIcon(a)],
            ]),
          ),
          const SizedBox(width: _wMore, child: Center(child: KIcon('more-vert', size: 18, color: K.g6))),
        ]),
      );

  static Widget _alertIcon(Alert a) => switch (a) {
        Alert.missedSession => const KIcon('calendar', size: 17, color: K.bad),
        Alert.pain => const KIcon('fire-flame', size: 17, color: K.bad),
        Alert.mood => const KIcon('emoji-sad', size: 17, color: K.bad),
        Alert.sleep => const KIcon('half-moon', size: 17, color: K.data),
        Alert.exercise => const KIcon('gym', size: 17, color: K.data),
        Alert.device => const KIcon('smartphone-device', size: 17, color: K.data),
      };
}

/// CPT pill: 24 high, radius 12, padding 8/10, 13px status glyph, Fira 12/500.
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
      CptState.done => KIcon('check-circle', size: 13, color: fg),
      CptState.notEligible => KIcon('xmark-circle', size: 13, color: fg),
      CptState.billed => KIcon('page', size: 13, color: fg),
      _ => CustomPaint(size: const Size(13, 13), painter: _Ring(fg, cpt.fraction)),
    };
    return Container(
      height: 24,
      padding: const EdgeInsets.only(left: 8, right: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: cpt.state == CptState.notStarted ? Border.all(color: K.g3) : null,
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        glyph,
        const SizedBox(width: 5),
        Text(cpt.code,
            style: kt(12, 500, fg, mono: true,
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
    const r = 4.64;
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
