import 'package:flutter/material.dart';
import '../data/demo_data.dart';
import '../theme/tokens.dart';
import '../widgets/icon.dart';
import 'patients_table.dart';
import 'table_config.dart';

/// Header info icon. Hover opens a legend card explaining every state the column can show.
class InfoLegend extends StatefulWidget {
  const InfoLegend(this.columnId, {super.key});
  final String columnId;
  @override
  State<InfoLegend> createState() => _InfoLegendState();
}

class _InfoLegendState extends State<InfoLegend> {
  bool hover = false;
  @override
  Widget build(BuildContext context) => Tooltip(
        richMessage: WidgetSpan(child: _card(widget.columnId)),
        padding: EdgeInsets.zero,
        verticalOffset: 14,
        preferBelow: true,
        waitDuration: const Duration(milliseconds: 120),
        exitDuration: const Duration(milliseconds: 80),
        decoration: BoxDecoration(
          color: K.g0,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: K.g3),
          boxShadow: [
            BoxShadow(color: K.shell.withAlpha(0x1F), blurRadius: 40, offset: const Offset(0, 16)),
            BoxShadow(color: K.shell.withAlpha(0x0F), blurRadius: 6, offset: const Offset(0, 2)),
          ],
        ),
        child: MouseRegion(
          cursor: SystemMouseCursors.help,
          onEnter: (_) => setState(() => hover = true),
          onExit: (_) => setState(() => hover = false),
          child: KIcon('info-circle', size: 15, color: hover ? K.navy : K.g6),
        ),
      );

  /// Card: a sand header band (icon tile, title, one short line), then the legend body.
  static Widget _card(String id) {
    final (icon, title, sub, body) = switch (id) {
      'billing' => ('page', 'Billing (CPT)', 'One pill per RTM code this cycle', _billing()),
      'active' => ('calendar', 'Active days in cycle', 'Active days out of days elapsed', _active()),
      'alerts' => ('bell', 'Alerts', 'What each icon means', _alerts()),
      'status' => ('check-circle', 'Billing status', 'Where the cycle stands', _status()),
      _ => ('info-circle', '', '', const <Widget>[]),
    };
    return DefaultTextStyle(
      style: kt(12.5, 500, K.g7),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          width: id == 'alerts' ? 344 : 330,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(
              color: K.sandTint,
              padding: const EdgeInsets.fromLTRB(14, 12, 16, 12),
              child: Row(children: [
                Container(
                  width: 32, height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: K.g0, borderRadius: BorderRadius.circular(9), border: Border.all(color: K.g3)),
                  child: KIcon(icon, size: 16, color: K.navy),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(title, style: kt(14, 700, K.g9)),
                    Text(sub, style: kt(12, 500, K.g6)),
                  ]),
                ),
              ]),
            ),
            Container(height: 1, color: K.g2),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: body),
            ),
          ]),
        ),
      ),
    );
  }

  static Widget _sub(String t) => Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 6),
        child: Text(t, style: kt(11.5, 700, K.g5, spacing: 4)),
      );

  static Widget _row(Widget lead, String label, [String? note, double leadW = 96]) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          SizedBox(width: leadW, child: Align(alignment: Alignment.centerLeft, child: lead)),
          Expanded(
            child: Text.rich(TextSpan(children: [
              TextSpan(text: label, style: kt(12.5, 600, K.g9)),
              if (note != null) TextSpan(text: '  $note', style: kt(12, 500, K.g6)),
            ])),
          ),
        ]),
      );

  static Widget _divider() => Padding(padding: const EdgeInsets.only(top: 8), child: Container(height: 1, color: K.g2));

  static List<Widget> _billing() => [
        _row(const CptPill(Cpt('98977', CptState.progress, .55)), 'In progress', 'ring fills toward the requirement'),
        _row(const CptPill(Cpt('98977', CptState.atRisk, .3)), 'At risk', 'may miss it by cycle end'),
        _row(const CptPill(Cpt('98980', CptState.notStarted, .04)), 'Not started'),
        _row(const CptPill(Cpt('98977', CptState.done)), 'Complete', 'ready to bill'),
        _row(const CptPill(Cpt('98977', CptState.notEligible)), 'Not eligible', 'can’t be met this cycle'),
        _row(const CptPill(Cpt('98977', CptState.billed)), 'Billed', 'claim sent'),
        _divider(),
        _sub('CODES'),
        for (final (c, d) in const [
          ('98975', 'Set-up and patient education'),
          ('98977', 'Device data, 16+ active days'),
          ('98980', 'Treatment management, first 20 min'),
          ('98981', 'Each additional 20 min'),
        ])
          _row(Text(c, style: kt(12.5, 600, K.g9, mono: true)), d, null, 56),
      ];

  static Widget _swatch(Color c, {bool tick = false}) => tick
      ? Container(width: 3, height: 14, decoration: BoxDecoration(color: K.shell, borderRadius: BorderRadius.circular(2)))
      : Container(width: 22, height: 8, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(4)));

  static List<Widget> _active() => [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: K.sandTint, borderRadius: BorderRadius.circular(10), border: Border.all(color: K.g2)),
          child: ActiveDays(caseloadOf('JE').first),
        ),
        const SizedBox(height: 8),
        _row(Text('9/12', style: kt(12.5, 600, K.g9, mono: true)), 'Active days / days elapsed', null, 44),
        _row(_swatch(K.data), 'Active days', 'sessions completed', 44),
        _row(_swatch(K.peach), 'Days elapsed', 'so far this cycle', 44),
        _row(_swatch(K.g2), 'Days left', 'in the 30-day cycle', 44),
        _row(_swatch(K.g3), 'Cycle ended', null, 44),
        _row(Padding(padding: const EdgeInsets.only(left: 9), child: _swatch(K.shell, tick: true)), '16-day target', 'needed to bill 98977', 44),
        _divider(),
        _sub('LINE UNDER THE BAR'),
        _row(Text('Needs 7', style: kt(11.5, 450, K.g6, mono: true)), 'More active days to reach 16', null, 64),
        _row(Text('Ends …', style: kt(11.5, 450, K.g6, mono: true)), 'Cycle end date, once the target is met or out of reach', null, 64),
      ];

  /// Two columns of colour-coded icons, two words each.
  static List<Widget> _alerts() => [
        Wrap(spacing: 10, runSpacing: 10, children: [
          for (final a in Alert.values)
            SizedBox(
              width: 150,
              child: Row(children: [
                Container(
                  width: 30, height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: alertTint(a), shape: BoxShape.circle),
                  child: KIcon(alertIcon(a), size: 16, color: alertColor(a)),
                ),
                const SizedBox(width: 9),
                Expanded(child: Text(alertLabel(a), style: kt(12.5, 600, K.g9))),
              ]),
            ),
        ]),
      ];

  static List<Widget> _status() => [
        for (final (s, c, d) in const [
          (BillingStatus.readyToBill, K.ok, '16+ active days reached'),
          (BillingStatus.onTrack, K.data, 'likely to reach 16 by cycle end'),
          (BillingStatus.atRisk, K.bad, 'may miss 16 without a nudge'),
          (BillingStatus.notEligible, K.notEligible, 'can’t reach 16 this cycle'),
          (BillingStatus.billed, K.g5, 'claim sent'),
        ])
          _row(Container(width: 9, height: 9, decoration: BoxDecoration(color: c, shape: BoxShape.circle)), statusLabel(s), d, 20),
      ];
}
