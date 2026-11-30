import 'package:flutter/material.dart';
import '../data/demo_data.dart';
import '../theme/tokens.dart';
import '../widgets/icon.dart';
import 'table_config.dart';

enum OptionsTab { columns, filters }

/// Opens the Columns / Filters modal. Returns the new state, or null when cancelled.
Future<(List<String>, TableFilters)?> showTableOptions(
  BuildContext context, {
  required OptionsTab tab,
  required List<String> columns,
  required TableFilters filters,
}) =>
    showDialog(
      context: context,
      barrierColor: K.shell.withAlpha(0x59),
      builder: (_) => _TableOptionsModal(tab: tab, columns: columns, filters: filters),
    );

class _TableOptionsModal extends StatefulWidget {
  const _TableOptionsModal({required this.tab, required this.columns, required this.filters});
  final OptionsTab tab;
  final List<String> columns;
  final TableFilters filters;
  @override
  State<_TableOptionsModal> createState() => _TableOptionsModalState();
}

class _TableOptionsModalState extends State<_TableOptionsModal> {
  late OptionsTab tab = widget.tab;
  late final cols = {...widget.columns};
  late final status = {...widget.filters.status};
  late final alerts = {...widget.filters.alerts};
  late final phase = {...widget.filters.phase};
  late bool flagged = widget.filters.flaggedOnly;

  int get filterCount => status.length + alerts.length + phase.length + (flagged ? 1 : 0);

  void _reset() => setState(() {
        if (tab == OptionsTab.columns) {
          cols
            ..clear()
            ..addAll(defaultColumns);
        } else {
          status.clear();
          alerts.clear();
          phase.clear();
          flagged = false;
        }
      });

  void _apply() {
    final ordered = [for (final c in allColumns) if (cols.contains(c.id)) c.id];
    Navigator.pop(context, (
      ordered,
      TableFilters(status: {...status}, alerts: {...alerts}, phase: {...phase}, flaggedOnly: flagged),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.sizeOf(context).height - 96;
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(24),
      child: Container(
        width: 600,
        constraints: BoxConstraints(maxHeight: maxH.clamp(320, 680)),
        decoration: BoxDecoration(
          color: K.g0,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: K.g3),
          boxShadow: [BoxShadow(color: K.shell.withAlpha(0x2E), blurRadius: 48, offset: const Offset(0, 20))],
        ),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _header(),
          Container(height: 1, color: K.g2),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
              child: tab == OptionsTab.columns ? _columns() : _filters(),
            ),
          ),
          Container(height: 1, color: K.g2),
          _footer(),
        ]),
      ),
    );
  }

  Widget _header() => Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 16, 16),
        child: Row(children: [
          _Segmented(
            value: tab,
            onChanged: (t) => setState(() => tab = t),
            filterCount: filterCount,
          ),
          const Spacer(),
          _IconButton('xmark', onTap: () => Navigator.pop(context)),
        ]),
      );

  // ── Columns ──
  Widget _columns() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${cols.length} of ${allColumns.length} columns shown. Patient always stays on.',
            style: kt(13, 500, K.g6)),
        for (final g in columnGroups) ...[
          const SizedBox(height: 20),
          _sectionLabel(g),
          const SizedBox(height: 4),
          LayoutBuilder(builder: (context, c) {
            final w = (c.maxWidth - 16) / 2;
            return Wrap(spacing: 16, children: [
              for (final col in allColumns.where((c) => c.group == g))
                SizedBox(width: w, child: _columnTile(col)),
            ]);
          }),
        ],
      ]);

  Widget _columnTile(ColumnDef c) {
    final on = cols.contains(c.id);
    return _Hover(
      enabled: !c.locked,
      onTap: () => setState(() => on ? cols.remove(c.id) : cols.add(c.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
        child: Row(children: [
          _Check(on, disabled: c.locked),
          const SizedBox(width: 10),
          Expanded(
            child: Text.rich(
              TextSpan(children: [
                TextSpan(text: c.label, style: kt(13.5, 500, c.locked ? K.g6 : K.g9)),
                if (c.note != null) TextSpan(text: '  ${c.note}', style: kt(12, 500, K.g5)),
              ]),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ]),
      ),
    );
  }

  // ── Filters ──
  Widget _filters() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Show patients that match all groups below. Within a group, any selection matches.',
            style: kt(13, 500, K.g6)),
        const SizedBox(height: 20),
        _sectionLabel('Billing status'),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final s in BillingStatus.values)
            _Chip(
              label: statusLabel(s),
              count: patients.where((p) => p.status == s).length,
              dot: _statusColor(s),
              selected: status.contains(s),
              onTap: () => setState(() => status.contains(s) ? status.remove(s) : status.add(s)),
            ),
        ]),
        const SizedBox(height: 24),
        _sectionLabel('Alerts'),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final a in Alert.values)
            _Chip(
              label: alertLabel(a),
              icon: alertIcon(a),
              count: patients.where((p) => p.alerts.contains(a)).length,
              selected: alerts.contains(a),
              onTap: () => setState(() => alerts.contains(a) ? alerts.remove(a) : alerts.add(a)),
            ),
        ]),
        const SizedBox(height: 24),
        _sectionLabel('Point in cycle'),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final (i, l) in const ['Days 1–10', 'Days 11–20', 'Days 21–30'].indexed)
            _Chip(
              label: l,
              mono: true,
              selected: phase.contains(i),
              onTap: () => setState(() => phase.contains(i) ? phase.remove(i) : phase.add(i)),
            ),
        ]),
        const SizedBox(height: 24),
        Container(height: 1, color: K.g2),
        const SizedBox(height: 8),
        _Hover(
          onTap: () => setState(() => flagged = !flagged),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            child: Row(children: [
              _Check(flagged),
              const SizedBox(width: 10),
              Expanded(child: Text('Only patients that need attention', style: kt(13.5, 500, K.g9))),
              Text('${patients.where((p) => p.flagged).length}', style: kt(13, 600, K.g6, mono: true)),
            ]),
          ),
        ),
      ]);

  static Color _statusColor(BillingStatus s) => switch (s) {
        BillingStatus.readyToBill => K.ok,
        BillingStatus.onTrack => K.data,
        BillingStatus.atRisk => K.bad,
        BillingStatus.notEligible => K.g3,
        BillingStatus.billed => K.g5,
      };

  Widget _sectionLabel(String t) => Padding(
        padding: const EdgeInsets.only(left: 0),
        child: Text(t, style: kt(12.5, 600, K.g6)),
      );

  Widget _footer() {
    final n = tab == OptionsTab.columns ? '${cols.length} columns' : (filterCount == 0 ? 'No filters' : '$filterCount filter${filterCount == 1 ? "" : "s"}');
    final shown = patients.where(TableFilters(status: status, alerts: alerts, phase: phase, flaggedOnly: flagged).matches).length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 14, 16, 14),
      child: Row(children: [
        GestureDetector(
          onTap: _reset,
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: Text(tab == OptionsTab.columns ? 'Reset to default' : 'Clear all',
                style: kt(13, 700, K.navy, deco: TextDecoration.underline)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(tab == OptionsTab.columns ? n : '$n · $shown of ${patients.length} patients',
              textAlign: TextAlign.right, style: kt(12.5, 500, K.g6)),
        ),
        const SizedBox(width: 16),
        _Button('Cancel', onTap: () => Navigator.pop(context)),
        const SizedBox(width: 8),
        _Button('Apply', primary: true, onTap: _apply),
      ]),
    );
  }
}

// ── Pieces ──

class _Segmented extends StatelessWidget {
  const _Segmented({required this.value, required this.onChanged, required this.filterCount});
  final OptionsTab value;
  final ValueChanged<OptionsTab> onChanged;
  final int filterCount;
  @override
  Widget build(BuildContext context) => Container(
        height: 40,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(color: K.g1, borderRadius: BorderRadius.circular(12), border: Border.all(color: K.g3)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          _seg(OptionsTab.columns, 'view-columns-3', 'Columns', null),
          _seg(OptionsTab.filters, 'filter', 'Filters', filterCount),
        ]),
      );

  Widget _seg(OptionsTab t, String icon, String label, int? count) {
    final on = value == t;
    return GestureDetector(
      onTap: () => onChanged(t),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: on ? K.g0 : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: on ? K.g3 : Colors.transparent),
            boxShadow: on ? [BoxShadow(color: K.shell.withAlpha(0x0F), blurRadius: 4, offset: const Offset(0, 1))] : null,
          ),
          child: Row(children: [
            KIcon(icon, size: 16, color: on ? K.g9 : K.g6),
            const SizedBox(width: 8),
            Text(label, style: kt(13.5, 600, on ? K.g9 : K.g6)),
            if (count != null && count > 0) ...[
              const SizedBox(width: 6),
              _CountBadge(count),
            ],
          ]),
        ),
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge(this.n);
  final int n;
  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minWidth: 18),
        height: 18,
        padding: const EdgeInsets.symmetric(horizontal: 5),
        alignment: Alignment.center,
        decoration: BoxDecoration(color: K.navy, borderRadius: BorderRadius.circular(9)),
        child: Text('$n', style: kt(11, 600, K.g0, mono: true)),
      );
}

class _Check extends StatelessWidget {
  const _Check(this.on, {this.disabled = false});
  final bool on, disabled;
  @override
  Widget build(BuildContext context) => AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        width: 16,
        height: 16,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: on ? (disabled ? K.g5 : K.navy) : K.g0,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: on ? (disabled ? K.g5 : K.navy) : K.g4, width: 1.5),
        ),
        child: on ? const KIcon('check', size: 12, color: K.g0) : null,
      );
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.selected, required this.onTap, this.count, this.icon, this.dot, this.mono = false});
  final String label;
  final bool selected, mono;
  final VoidCallback onTap;
  final int? count;
  final String? icon;
  final Color? dot;
  @override
  Widget build(BuildContext context) {
    final fg = selected ? K.navy : K.g7;
    return GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: selected ? K.dataLight.withAlpha(0x59) : K.g0,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: selected ? K.navy : K.g3, width: selected ? 1.5 : 1),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (selected) ...[KIcon('check', size: 14, color: fg), const SizedBox(width: 6)]
            else if (dot != null) ...[
              Container(width: 9, height: 9, decoration: BoxDecoration(color: dot, shape: BoxShape.circle)),
              const SizedBox(width: 8),
            ] else if (icon != null) ...[KIcon(icon!, size: 15, color: K.g6), const SizedBox(width: 7)],
            Text(label, style: mono ? kt(12.5, 500, fg, mono: true) : kt(13, 600, fg)),
            if (count != null) ...[
              const SizedBox(width: 8),
              Text('$count', style: kt(12, 500, selected ? K.navy : K.g5, mono: true)),
            ],
          ]),
        ),
      ),
    );
  }
}

class _Hover extends StatefulWidget {
  const _Hover({required this.child, required this.onTap, this.enabled = true});
  final Widget child;
  final VoidCallback onTap;
  final bool enabled;
  @override
  State<_Hover> createState() => _HoverState();
}

class _HoverState extends State<_Hover> {
  bool hover = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
        cursor: widget.enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onEnter: (_) => setState(() => hover = true),
        onExit: (_) => setState(() => hover = false),
        child: GestureDetector(
          onTap: widget.enabled ? widget.onTap : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            decoration: BoxDecoration(
              color: hover && widget.enabled ? K.g1 : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: widget.child,
          ),
        ),
      );
}

class _IconButton extends StatelessWidget {
  const _IconButton(this.icon, {required this.onTap});
  final String icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => _Hover(
        onTap: onTap,
        child: SizedBox(width: 36, height: 36, child: Center(child: KIcon(icon, size: 18, color: K.g6))),
      );
}

class _Button extends StatelessWidget {
  const _Button(this.label, {required this.onTap, this.primary = false});
  final String label;
  final VoidCallback onTap;
  final bool primary;
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Container(
            height: 38,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: primary ? K.navy : K.g0,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: primary ? K.navy : K.g3),
            ),
            child: Text(label, style: kt(13.5, 600, primary ? K.g0 : K.g7)),
          ),
        ),
      );
}
