import 'package:flutter/material.dart';
import '../data/demo_data.dart';
import '../theme/tokens.dart';
import '../widgets/icon.dart';
import 'table_config.dart';

/// Columns modal. Returns the new column ids, or null when cancelled.
Future<List<String>?> showColumnsModal(BuildContext context, List<String> columns) =>
    showDialog(context: context, barrierColor: K.shell.withAlpha(0x59), builder: (_) => _ColumnsModal(columns));

/// Filters modal. Returns the new filters, or null when cancelled.
Future<TableFilters?> showFiltersModal(BuildContext context, TableFilters filters) =>
    showDialog(context: context, barrierColor: K.shell.withAlpha(0x59), builder: (_) => _FiltersModal(filters));

// ── Columns ──

class _ColumnsModal extends StatefulWidget {
  const _ColumnsModal(this.initial);
  final List<String> initial;
  @override
  State<_ColumnsModal> createState() => _ColumnsModalState();
}

class _ColumnsModalState extends State<_ColumnsModal> {
  late final cols = {...widget.initial};

  bool get _isDefault => cols.length == defaultColumns.length && cols.containsAll(defaultColumns);

  @override
  Widget build(BuildContext context) => _Shell(
        icon: 'view-columns-3',
        title: 'Columns',
        subtitle: 'Choose what the patient table shows.',
        sections: [
          for (final g in columnGroups)
            () {
              final inCat = [for (final c in allColumns) if (c.group == g) c];
              final toggleable = inCat.where((c) => !c.locked).toList();
              final allOn = toggleable.every((c) => cols.contains(c.id));
              return _Section(
                label: g,
                count: inCat.where((c) => cols.contains(c.id)).length,
                action: toggleable.isEmpty
                    ? null
                    : (allOn ? 'Clear' : 'Select all', () => setState(() {
                          for (final c in toggleable) {
                            allOn ? cols.remove(c.id) : cols.add(c.id);
                          }
                        })),
                rows: [
                  for (final c in inCat)
                    _Row(
                      label: c.label,
                      note: c.locked ? 'Always shown' : c.note,
                      on: cols.contains(c.id),
                      disabled: c.locked,
                      onTap: () => setState(() => cols.contains(c.id) ? cols.remove(c.id) : cols.add(c.id)),
                    ),
                ],
              );
            }(),
        ],
        resetLabel: 'Reset to default',
        resetIcon: 'undo',
        canReset: !_isDefault,
        onReset: () => setState(() => cols
          ..clear()
          ..addAll(defaultColumns)),
        summary: '${cols.length} of ${allColumns.length} shown',
        onApply: () => Navigator.pop(context, [for (final c in allColumns) if (cols.contains(c.id)) c.id]),
      );
}

// ── Filters ──

class _FiltersModal extends StatefulWidget {
  const _FiltersModal(this.initial);
  final TableFilters initial;
  @override
  State<_FiltersModal> createState() => _FiltersModalState();
}

class _FiltersModalState extends State<_FiltersModal> {
  late final status = {...widget.initial.status};
  late final alerts = {...widget.initial.alerts};
  late final onboarding = {...widget.initial.onboarding};
  late int? endsWithin = widget.initial.endsWithin;
  late bool flagged = widget.initial.flaggedOnly;

  TableFilters get _current =>
      TableFilters(status: {...status}, alerts: {...alerts}, onboarding: {...onboarding}, endsWithin: endsWithin, flaggedOnly: flagged, search: widget.initial.search);

  @override
  Widget build(BuildContext context) {
    final f = _current;
    final shown = patients.where(f.matches).length;
    return _Shell(
      icon: 'filter',
      title: 'Filters',
      subtitle: 'Patients must match every category you set.',
      sections: [
        _Section(
          label: 'Billing status',
          count: status.length,
          action: status.isEmpty ? null : ('Clear', () => setState(status.clear)),
          rows: [
            for (final s in BillingStatus.values)
              _Row(
                label: statusLabel(s),
                dot: _statusColor(s),
                count: patients.where((p) => p.status == s).length,
                on: status.contains(s),
                onTap: () => setState(() => status.contains(s) ? status.remove(s) : status.add(s)),
              ),
          ],
        ),
        _Section(
          label: 'Onboarding',
          count: onboarding.length,
          action: onboarding.isEmpty ? null : ('Clear', () => setState(onboarding.clear)),
          rows: [
            for (final o in Onboarding.values)
              _Row(
                label: onboardingLabel(o),
                count: patients.where((p) => p.stage == o).length,
                on: onboarding.contains(o),
                onTap: () => setState(() => onboarding.contains(o) ? onboarding.remove(o) : onboarding.add(o)),
              ),
          ],
        ),
        _Section(
          label: 'Alerts',
          count: alerts.length,
          action: alerts.isEmpty ? null : ('Clear', () => setState(alerts.clear)),
          rows: [
            for (final a in Alert.values)
              _Row(
                label: alertLabel(a),
                icon: alertIcon(a),
                iconColor: alertColor(a),
                count: patients.where((p) => p.alerts.contains(a)).length,
                on: alerts.contains(a),
                onTap: () => setState(() => alerts.contains(a) ? alerts.remove(a) : alerts.add(a)),
              ),
          ],
        ),
        _Section(
          label: 'Cycle ends within',
          count: endsWithin == null ? 0 : 1,
          action: endsWithin == null ? null : ('Clear', () => setState(() => endsWithin = null)),
          rows: [
            for (final n in TableFilters.endsWithinOptions)
              _Row(
                label: 'Next $n days',
                radio: true,
                count: patients.where(TableFilters(endsWithin: n).matches).length,
                on: endsWithin == n,
                onTap: () => setState(() => endsWithin = endsWithin == n ? null : n),
              ),
          ],
        ),
        _Section(
          label: 'Needs attention',
          count: flagged ? 1 : 0,
          rows: [
            _Row(
              label: 'Only patients that need attention',
              note: 'Red flag in the table',
              count: patients.where((p) => p.flagged).length,
              on: flagged,
              onTap: () => setState(() => flagged = !flagged),
            ),
          ],
        ),
      ],
      resetLabel: f.count == 0 ? 'Clear all' : 'Clear all (${f.count})',
      resetIcon: 'xmark',
      canReset: f.count > 0,
      onReset: () => setState(() {
        status.clear();
        alerts.clear();
        onboarding.clear();
        endsWithin = null;
        flagged = false;
      }),
      summary: f.count == 0 ? 'All ${patients.length} patients' : '$shown of ${patients.length} patients',
      onApply: () => Navigator.pop(context, _current),
    );
  }

  static Color _statusColor(BillingStatus s) => switch (s) {
        BillingStatus.readyToBill => K.ok,
        BillingStatus.onTrack => K.data,
        BillingStatus.atRisk => K.bad,
        BillingStatus.notEligible => K.notEligible,
        BillingStatus.billed => K.g5,
      };
}

// ── Shared shell: 560 × up to 480, radius 16. Header / [categories | one scrolling list] / footer ──

class _Section {
  const _Section({required this.label, required this.count, required this.rows, this.action});
  final String label;
  final int count; // selected in this section
  final List<Widget> rows;
  final (String, VoidCallback)? action;
}

class _Shell extends StatefulWidget {
  const _Shell({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.sections,
    required this.resetLabel,
    required this.resetIcon,
    required this.canReset,
    required this.onReset,
    required this.summary,
    required this.onApply,
  });
  final String icon, title, subtitle, resetLabel, resetIcon, summary;
  final List<_Section> sections;
  final bool canReset;
  final VoidCallback onReset, onApply;
  @override
  State<_Shell> createState() => _ShellState();
}

/// Left: categories. Right: every section in one scroll. Clicking a category scrolls to it;
/// scrolling highlights the category whose section is at the top.
class _ShellState extends State<_Shell> {
  final scroll = ScrollController();
  final viewportKey = GlobalKey();
  late final keys = [for (final _ in widget.sections) GlobalKey()];
  int active = 0;
  bool jumping = false;

  @override
  void initState() {
    super.initState();
    scroll.addListener(_spy);
  }

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  void _spy() {
    if (jumping) return;
    final viewport = viewportKey.currentContext?.findRenderObject() as RenderBox?;
    if (viewport == null) return;
    var next = 0;
    if (scroll.position.pixels >= scroll.position.maxScrollExtent - 2) {
      next = keys.length - 1;
    } else {
      for (final (i, k) in keys.indexed) {
        final box = k.currentContext?.findRenderObject() as RenderBox?;
        if (box == null) continue;
        if (box.localToGlobal(Offset.zero, ancestor: viewport).dy <= 24) next = i;
      }
    }
    if (next != active) setState(() => active = next);
  }

  Future<void> _jump(int i) async {
    setState(() {
      active = i;
      jumping = true;
    });
    final ctx = keys[i].currentContext;
    if (ctx != null) {
      await Scrollable.ensureVisible(ctx, duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
    }
    jumping = false;
  }

  @override
  Widget build(BuildContext context) {
    final h = (MediaQuery.sizeOf(context).height - 96).clamp(320.0, 480.0);
    final sections = widget.sections;
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(24),
      child: Container(
        width: 560,
        height: h,
        decoration: BoxDecoration(
          color: K.g0,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: K.g3),
          boxShadow: [BoxShadow(color: K.shell.withAlpha(0x2E), blurRadius: 48, offset: const Offset(0, 20))],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 14),
            child: Row(children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: K.g1, borderRadius: BorderRadius.circular(10), border: Border.all(color: K.g3)),
                child: KIcon(widget.icon, size: 17, color: K.g9),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(widget.title, style: kt(16, 700, K.g9, spacing: -1)),
                  const SizedBox(height: 1),
                  Text(widget.subtitle, style: kt(12.5, 500, K.g6)),
                ]),
              ),
              _IconButton('xmark', onTap: () => Navigator.pop(context)),
            ]),
          ),
          Container(height: 1, color: K.g2),
          Expanded(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Container(
                width: 196,
                decoration: const BoxDecoration(color: K.sandTint, border: Border(right: BorderSide(color: K.g2))),
                child: ListView(padding: const EdgeInsets.all(8), children: [
                  for (final (i, c) in sections.indexed)
                    _Category(label: c.label, count: c.count, active: i == active, onTap: () => _jump(i)),
                ]),
              ),
              Expanded(
                child: SingleChildScrollView(
                  key: viewportKey,
                  controller: scroll,
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    for (final (i, sec) in sections.indexed) ...[
                      if (i > 0) Padding(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6), child: Container(height: 1, color: K.g2)),
                      Padding(
                        key: keys[i],
                        padding: const EdgeInsets.fromLTRB(8, 10, 8, 4),
                        child: Row(children: [
                          Expanded(child: Text(sec.label, style: kt(12.5, 600, K.g6))),
                          if (sec.action != null) _TextLink(sec.action!.$1, onTap: sec.action!.$2, small: true),
                        ]),
                      ),
                      ...sec.rows,
                    ],
                    // Room so the last section can scroll to the top.
                    SizedBox(height: (h - 220).clamp(16.0, 200.0)),
                  ]),
                ),
              ),
            ]),
          ),
          Container(height: 1, color: K.g2),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
            child: Row(children: [
              _ResetButton(widget.resetLabel, icon: widget.resetIcon, enabled: widget.canReset, onTap: widget.onReset),
              const SizedBox(width: 12),
              Expanded(child: Text(widget.summary, textAlign: TextAlign.right, style: kt(12.5, 500, K.g6))),
              const SizedBox(width: 14),
              _Button('Cancel', onTap: () => Navigator.pop(context)),
              const SizedBox(width: 8),
              _Button('Apply', primary: true, onTap: widget.onApply),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// Footer reset: a real button so it reads as an action. Light-blue when there is something to clear.
class _ResetButton extends StatefulWidget {
  const _ResetButton(this.label, {required this.icon, required this.enabled, required this.onTap});
  final String label, icon;
  final bool enabled;
  final VoidCallback onTap;
  @override
  State<_ResetButton> createState() => _ResetButtonState();
}

class _ResetButtonState extends State<_ResetButton> {
  bool hover = false;
  @override
  Widget build(BuildContext context) {
    final on = widget.enabled;
    final fg = on ? K.navy : K.g5;
    return MouseRegion(
      cursor: on ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => hover = true),
      onExit: (_) => setState(() => hover = false),
      child: GestureDetector(
        onTap: on ? widget.onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          height: 38,
          padding: const EdgeInsets.only(left: 11, right: 14),
          decoration: BoxDecoration(
            color: on ? (hover ? K.accent : K.chipBlue) : K.g1,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: on ? K.accent : K.g3),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            KIcon(widget.icon, size: 15, color: fg),
            const SizedBox(width: 7),
            Text(widget.label, style: kt(13.5, 700, fg)),
          ]),
        ),
      ),
    );
  }
}

class _Category extends StatefulWidget {
  const _Category({required this.label, required this.count, required this.active, required this.onTap});
  final String label;
  final int count;
  final bool active;
  final VoidCallback onTap;
  @override
  State<_Category> createState() => _CategoryState();
}

class _CategoryState extends State<_Category> {
  bool hover = false;
  @override
  Widget build(BuildContext context) {
    final a = widget.active;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => hover = true),
      onExit: (_) => setState(() => hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          height: 38,
          margin: const EdgeInsets.only(bottom: 2),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: a ? K.chipBlue : (hover ? K.g2 : K.g2.withAlpha(0)),
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: a ? K.accent : K.accent.withAlpha(0)),
          ),
          child: Row(children: [
            // Navy marker on the selected category.
            AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              width: 3, height: 18,
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(color: a ? K.navy : K.navy.withAlpha(0), borderRadius: BorderRadius.circular(2)),
            ),
            Expanded(
              child: Text(widget.label,
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: kt(13.5, a ? 700 : 500, a ? K.navy : K.g7)),
            ),
            if (widget.count > 0) _CountBadge(widget.count),
          ]),
        ),
      ),
    );
  }
}

/// One option on the right: checkbox (or radio), optional dot / icon, label, note, patient count.
class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.on,
    required this.onTap,
    this.disabled = false,
    this.radio = false,
    this.note,
    this.count,
    this.icon,
    this.dot,
    this.iconColor,
  });
  final Color? iconColor;
  final String label;
  final bool on, disabled, radio;
  final VoidCallback onTap;
  final String? note, icon;
  final int? count;
  final Color? dot;
  @override
  Widget build(BuildContext context) => _Hover(
        enabled: !disabled,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
          child: Row(children: [
            _Check(on, disabled: disabled, round: radio),
            const SizedBox(width: 12),
            if (dot != null) ...[
              Container(width: 9, height: 9, decoration: BoxDecoration(color: dot, shape: BoxShape.circle)),
              const SizedBox(width: 8),
            ] else if (icon != null) ...[
              KIcon(icon!, size: 15, color: iconColor ?? K.g6),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Text.rich(
                TextSpan(children: [
                  TextSpan(text: label, style: kt(13.5, 500, disabled ? K.g6 : K.g9)),
                  if (note != null) TextSpan(text: '  $note', style: kt(12, 500, K.g5)),
                ]),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (count != null) Text('$count', style: kt(12.5, 500, K.g5, mono: true)),
          ]),
        ),
      );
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


// ── Pieces ──
// Hover fills fade to a transparent copy of the same colour, never to Colors.transparent
// (transparent black), which flashed a dark tint on mouse-out.

class _Check extends StatelessWidget {
  const _Check(this.on, {this.disabled = false, this.round = false});
  final bool on, disabled, round;
  @override
  Widget build(BuildContext context) => AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        width: 16,
        height: 16,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: on ? (disabled ? K.g5 : K.navy) : K.g0,
          borderRadius: BorderRadius.circular(round ? 8 : 5),
          border: Border.all(color: on ? (disabled ? K.g5 : K.navy) : K.g4, width: 1.5),
        ),
        child: on
            ? (round
                ? Container(width: 6, height: 6, decoration: const BoxDecoration(color: K.g0, shape: BoxShape.circle))
                : const KIcon('check', size: 12, color: K.g0))
            : null,
      );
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
              color: hover && widget.enabled ? K.g1 : K.g1.withAlpha(0),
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

class _TextLink extends StatelessWidget {
  const _TextLink(this.label, {required this.onTap, this.small = false});
  final String label;
  final VoidCallback onTap;
  final bool small;
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Text(label, style: kt(small ? 12.5 : 13, 700, K.navy, deco: TextDecoration.underline)),
        ),
      );
}

class _Button extends StatefulWidget {
  const _Button(this.label, {required this.onTap, this.primary = false});
  final String label;
  final VoidCallback onTap;
  final bool primary;
  @override
  State<_Button> createState() => _ButtonState();
}

class _ButtonState extends State<_Button> {
  bool hover = false;
  @override
  Widget build(BuildContext context) {
    final p = widget.primary;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => hover = true),
      onExit: (_) => setState(() => hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: p ? (hover ? K.shell : K.navy) : (hover ? K.g1 : K.g0),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: p ? (hover ? K.shell : K.navy) : (hover ? K.g4 : K.g3)),
          ),
          child: Text(widget.label, style: kt(13.5, 600, p ? K.g0 : K.g7)),
        ),
      ),
    );
  }
}
