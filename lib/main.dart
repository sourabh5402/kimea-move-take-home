import 'package:flutter/material.dart';
import 'theme/tokens.dart';
import 'widgets/icon.dart';
import 'home/home_body.dart';
import 'theme/menu_style.dart';
import 'data/demo_data.dart';
import 'widgets/skeleton.dart';
import 'home/table_config.dart';

void main() => runApp(const KimiaApp());

class KimiaApp extends StatelessWidget {
  const KimiaApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Kimia Move RTM',
        debugShowCheckedModeBanner: false,
        theme: kimiaTheme(),
        home: const DashboardShell(),
      );
}

/// Navy frame: full-width top bar, sidebar below it, one white sheet for content.
class DashboardShell extends StatefulWidget {
  const DashboardShell({super.key});
  @override
  State<DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends State<DashboardShell> {
  bool collapsed = false;
  @override
  Widget build(BuildContext context) => Scaffold(
        body: Column(children: [
          _TopBar(collapsed: collapsed, onToggle: () => setState(() => collapsed = !collapsed)),
          Expanded(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              _Sidebar(collapsed: collapsed),
              Expanded(
                child: Container(
                  margin: const EdgeInsets.fromLTRB(0, 0, 12, 16),
                  decoration: BoxDecoration(color: K.g0, borderRadius: BorderRadius.circular(20)),
                  clipBehavior: Clip.antiAlias,
                  child: const _SheetPlaceholder(),
                ),
              ),
            ]),
          ),
        ]),
      );
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.collapsed, required this.onToggle});
  final bool collapsed;
  final VoidCallback onToggle;
  static const _dur = Duration(milliseconds: 200);

  /// Collapse button sits over the sidebar icons, logo to its right. Search + scope are centred
  /// over the white sheet, so they slide with the sidebar.
  @override
  Widget build(BuildContext context) => SizedBox(
        height: 70,
        child: Stack(children: [
          // Search + scope: centred on the sheet, shrinking the search before it can touch the logo or the right controls.
          LayoutBuilder(builder: (context, c) {
            const scopeW = 150.0, gap = 16.0, logoEnd = 190.0, rightW = 230.0;
            final centre = ((collapsed ? 72 : 236) + c.maxWidth - 12) / 2;
            final half = [centre - logoEnd, c.maxWidth - rightW - centre].reduce((x, y) => x < y ? x : y);
            final searchW = (half * 2 - gap - scopeW).clamp(140.0, 420.0);
            final groupW = searchW + gap + scopeW;
            return Stack(children: [
              AnimatedPositioned(
                duration: _dur,
                curve: Curves.easeOutCubic,
                left: centre - groupW / 2, width: groupW, top: 0, bottom: 0,
                child: Row(children: [
                  _SearchField(width: searchW),                  const SizedBox(width: gap),
                  const _ScopeMenu(width: scopeW),                ]),
              ),
            ]);
          }),
          Positioned(
            left: 19, top: 0, bottom: 0,
            child: Row(children: [
              _CollapseButton(collapsed: collapsed, onTap: onToggle),
              const SizedBox(width: 12),
              Container(width: 22, height: 22, decoration: BoxDecoration(color: K.accent, borderRadius: BorderRadius.circular(6))),
              const SizedBox(width: 10),
              const Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('KIMIA', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16, letterSpacing: 1.5)),
                Text('Move RTM', style: TextStyle(color: K.shellTx, fontSize: 11, fontWeight: FontWeight.w500)),
              ]),
            ]),
          ),
          Positioned(
            right: 18, top: 0, bottom: 0,
            child: Row(children: [
              const _AlertsBell(),
              const SizedBox(width: 12),
              Container(
                height: 38, padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(color: K.accent, borderRadius: BorderRadius.circular(12)),
                child: const Row(children: [
                  KIcon('plus', size: 16, color: K.g9), SizedBox(width: 6),
                  Text('Add patient', style: TextStyle(color: K.g9, fontWeight: FontWeight.w600, fontSize: 14)),
                ]),
              ),
            ]),
          ),
        ]),
      );

}

class _CollapseButton extends StatefulWidget {
  const _CollapseButton({required this.collapsed, required this.onTap});
  final bool collapsed;
  final VoidCallback onTap;
  @override
  State<_CollapseButton> createState() => _CollapseButtonState();
}

class _CollapseButtonState extends State<_CollapseButton> {
  bool hover = false;
  @override
  Widget build(BuildContext context) => Tooltip(
        message: widget.collapsed ? 'Expand menu' : 'Collapse menu',
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => hover = true),
          onExit: (_) => setState(() => hover = false),
          child: GestureDetector(
            onTap: widget.onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              width: 34, height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: hover ? K.shell2 : K.shell2.withAlpha(0), borderRadius: BorderRadius.circular(10)),
              child: KIcon(widget.collapsed ? 'sidebar-expand' : 'sidebar-collapse', size: 18, color: hover ? K.g0 : K.shellTx),
            ),
          ),
        ),
      );
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.collapsed});
  final bool collapsed;
  static const _items = [
    ('home-simple', 'Home'), ('chat-bubble', 'Messages'), ('list', 'Programs & templates'),
    ('gym', 'Exercise library'), ('book', 'Resources'), ('settings', 'Settings'),
  ];
  @override
  Widget build(BuildContext context) => AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        width: collapsed ? 72 : 236,
        child: ClipRect(
          child: OverflowBox(
            alignment: Alignment.topLeft,
            minWidth: 0,
            maxWidth: collapsed ? 72 : 236,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                for (final (i, it) in _items.indexed) _item(i == 0, it.$1, it.$2),
                const Spacer(),
                collapsed
                    ? const Tooltip(message: 'Jordan Ellis, PT', child: Center(child: _Avatar()))
                    : const Row(children: [
                        _Avatar(),
                        SizedBox(width: 10),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Jordan Ellis, PT', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13.5)),
                          Text('Physical Therapist', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: K.shellTx, fontSize: 12)),
                        ])),
                      ]),
              ]),
            ),
          ),
        ),
      );

  Widget _item(bool active, String icon, String label) {
    final glyph = KIcon(icon, size: 16, color: active ? K.accent : K.shellTx2);
    final badge = label == 'Messages';
    final box = Container(
      height: 40, margin: const EdgeInsets.only(bottom: 2),
      padding: EdgeInsets.symmetric(horizontal: collapsed ? 0 : 12),
      decoration: BoxDecoration(color: active ? K.shell2 : null, borderRadius: BorderRadius.circular(10)),
      child: collapsed
          ? Center(
              child: Stack(clipBehavior: Clip.none, children: [
                glyph,
                if (badge)
                  Positioned(right: -5, top: -4, child: Container(width: 8, height: 8,
                      decoration: BoxDecoration(color: K.accent, shape: BoxShape.circle, border: Border.all(color: K.shell, width: 1.5)))),
              ]),
            )
          : Row(children: [
              glyph,
              const SizedBox(width: 10),
              Expanded(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: active ? Colors.white : K.shellTx, fontSize: 14, fontWeight: active ? FontWeight.w600 : FontWeight.w500))),
              if (badge)
                Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                    decoration: BoxDecoration(color: K.accent, borderRadius: BorderRadius.circular(7)),
                    child: const Text('3', style: TextStyle(fontFamily: K.mono, fontSize: 13, color: K.g9))),
            ]),
    );
    return collapsed ? Tooltip(message: label, waitDuration: const Duration(milliseconds: 300), child: box) : box;
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar();
  @override
  Widget build(BuildContext context) => const CircleAvatar(
      radius: 17, backgroundColor: K.g2, child: Text('JE', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: K.g9)));
}

class _SheetPlaceholder extends StatelessWidget {
  const _SheetPlaceholder();
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(
          color: K.sandTint, height: 50, padding: const EdgeInsets.symmetric(horizontal: 32),
          child: ValueListenableBuilder(
            valueListenable: scope,
            builder: (context, id, _) => Row(children: [
              const Text('Good morning, Jordan', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: K.g9)),
              const SizedBox(width: 10),
              Text(
                switch (id) {
                  'JE' => "Here's how your patients are doing today",
                  'clinic' => "Here's how the whole clinic is doing today",
                  _ => "Here's how ${physioById(id).first}'s patients are doing today",
                },
                style: const TextStyle(color: K.g6, fontSize: 14.5),
              ),
              const Spacer(),
              const Text('11/27/2026', style: TextStyle(fontFamily: K.mono, color: K.g6, fontSize: 13)),
            ]),
          ),
        ),
        Container(height: 1, color: K.g3),
        const Expanded(child: HomeBody()),
      ]);
}

/// Scope picker: My patients, Clinic-wide, or one physiotherapist's caseload.
class _ScopeMenu extends StatefulWidget {
  const _ScopeMenu({required this.width});
  final double width;
  @override
  State<_ScopeMenu> createState() => _ScopeMenuState();
}

class _ScopeMenuState extends State<_ScopeMenu> {
  final controller = MenuController();
  String get current => scope.value;
  bool hover = false;

  void _pick(String v) {
    controller.close();
    if (v == scope.value) return;
    FakeLoad.run(FakeLoad.page, minMs: 500, maxMs: 1400);
    scope.value = v;
    setState(() {});
  }

  String get _label => switch (current) {
        'JE' => 'My patients',
        'clinic' => 'Clinic-wide',
        final id => physioById(id).name,
      };

  @override
  Widget build(BuildContext context) => MenuAnchor(
        controller: controller,
        alignmentOffset: const Offset(0, 8),
        style: kMenuStyle(),
        menuChildren: [
          _ScopeItem(lead: const _Initials('JE'), label: 'My patients', sub: 'Jordan Ellis, PT · ${caseloadOf('JE').length}', selected: current == 'JE', onTap: () => _pick('JE')),
          _ScopeItem(
            lead: const _Initials(null),
            label: 'Clinic-wide',
            sub: 'All physiotherapists · ${clinicPatients.length}',
            selected: current == 'clinic',
            onTap: () => _pick('clinic'),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 6),
            child: Text('Physiotherapists', style: kt(12, 600, K.g6)),
          ),
          for (final p in physios.skip(1))
            _ScopeItem(lead: _Initials(p.id), label: '${p.name}, ${p.title}', sub: '${caseloadOf(p.id).length} patients', selected: current == p.id, onTap: () => _pick(p.id)),
        ],
        builder: (context, c, _) => MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => hover = true),
          onExit: (_) => setState(() => hover = false),
          child: GestureDetector(
            onTap: () => c.isOpen ? c.close() : c.open(),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              width: widget.width,
              height: 38,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: _topFieldDeco(hover || c.isOpen),
              child: Row(children: [
                Expanded(
                  child: Text(_label,
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: K.shell, fontWeight: FontWeight.w700, fontSize: 14)),
                ),
                const SizedBox(width: 8),
                AnimatedRotation(
                  turns: c.isOpen ? .5 : 0,
                  duration: const Duration(milliseconds: 150),
                  child: const KIcon('nav-arrow-down', size: 14, color: K.shell),
                ),
              ]),
            ),
          ),
        ),
      );
}

class _Initials extends StatelessWidget {
  const _Initials(this.text);
  final String? text; // null = group icon
  @override
  Widget build(BuildContext context) => Container(
        width: 28, height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: text == null ? K.chipBlue : K.g2, shape: BoxShape.circle),
        child: text == null
            ? const KIcon('group', size: 15, color: K.navy)
            : Text(text!, style: kt(11, 700, K.g9)),
      );
}

class _ScopeItem extends StatefulWidget {
  const _ScopeItem({required this.lead, required this.label, required this.sub, required this.selected, required this.onTap});
  final Widget lead;
  final String label, sub;
  final bool selected;
  final VoidCallback onTap;
  @override
  State<_ScopeItem> createState() => _ScopeItemState();
}

class _ScopeItemState extends State<_ScopeItem> {
  bool hover = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => hover = true),
        onExit: (_) => setState(() => hover = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: Container(
            width: 260,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: widget.selected ? K.chipBlue : (hover ? K.g1 : K.g0),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(children: [
              widget.lead,
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(widget.label, style: kt(13.5, widget.selected ? 700 : 600, widget.selected ? K.navy : K.g9)),
                  Text(widget.sub, style: kt(12, 500, K.g6)),
                ]),
              ),
              if (widget.selected) const KIcon('check', size: 15, color: K.navy),
            ]),
          ),
        ),
      );
}

/// Bell: count of alerts in the current scope; click lists them (patient + alert).
class _AlertsBell extends StatefulWidget {
  const _AlertsBell();
  @override
  State<_AlertsBell> createState() => _AlertsBellState();
}

class _AlertsBellState extends State<_AlertsBell> {
  final controller = MenuController();
  bool hover = false;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
        valueListenable: scope,
        builder: (context, _, _) {
          final items = [for (final p in patients) for (final a in p.alerts) (p, a)];
          return MenuAnchor(
            controller: controller,
            alignmentOffset: const Offset(-330, 10),
            style: kMenuStyle().copyWith(padding: const WidgetStatePropertyAll(EdgeInsets.zero)),
            menuChildren: [
              SizedBox(
                width: 380,
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  // Header: bell, centred title, unread count
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                    child: Row(children: [
                      const KIcon('bell', size: 20, color: K.navy),
                      Expanded(child: Text('Alerts', textAlign: TextAlign.center, style: kt(16, 700, K.g9))),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(color: K.chipBlue, borderRadius: BorderRadius.circular(10)),
                        child: Text('${items.length.clamp(0, 3)} new', style: kt(11.5, 700, K.navy)),
                      ),
                    ]),
                  ),
                  Container(height: 1, color: K.g2),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 420),
                    child: SingleChildScrollView(
                      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        for (final (i, (p, a)) in items.indexed) ...[
                          if (i > 0) Container(height: 1, color: K.g2),
                          _AlertItem(p.name, a, unread: i < 3, ago: const ['5 min ago', '21 min ago', '1 hr ago', '2 hrs ago', '3 hrs ago', '5 hrs ago', 'Yesterday'][i.clamp(0, 6)]),
                        ],
                      ]),
                    ),
                  ),
                  Container(height: 1, color: K.g2),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Text('See all alerts', textAlign: TextAlign.center, style: kt(13.5, 700, K.navy)),
                  ),
                ]),
              ),
            ],
            builder: (context, c, _) => MouseRegion(
              cursor: SystemMouseCursors.click,
              onEnter: (_) => setState(() => hover = true),
              onExit: (_) => setState(() => hover = false),
              child: GestureDetector(
                onTap: () => c.isOpen ? c.close() : c.open(),
                child: Stack(clipBehavior: Clip.none, children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 120),
                    height: 38, width: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: hover || c.isOpen ? K.g0 : K.field, borderRadius: BorderRadius.circular(12)),
                    child: const KIcon('bell', size: 16, color: K.shell),
                  ),
                  if (items.isNotEmpty)
                    Positioned(right: -6, top: -6, child: Container(
                      height: 19, constraints: const BoxConstraints(minWidth: 19),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: K.pink, borderRadius: BorderRadius.circular(10)),
                      child: Text('${items.length}', style: const TextStyle(fontFamily: K.mono, color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)))),
                ]),
              ),
            ),
          );
        },
      );
}

class _AlertItem extends StatefulWidget {
  const _AlertItem(this.name, this.alert, {required this.unread, required this.ago});
  final String name, ago;
  final Alert alert;
  final bool unread;
  @override
  State<_AlertItem> createState() => _AlertItemState();
}

/// Row: avatar with alert badge, name, what happened, time. Unread rows get a navy bar and strong text.
class _AlertItemState extends State<_AlertItem> {
  bool hover = false;
  static String _what(Alert a) => switch (a) {
        Alert.missedSession => 'Missed a session',
        Alert.pain => 'Reported high pain',
        Alert.mood => 'Reported low mood',
        Alert.sleep => 'Reported poor sleep',
        Alert.exercise => 'Struggled with an exercise',
        Alert.device => 'Hasn’t opened the app',
      };
  @override
  Widget build(BuildContext context) {
    final u = widget.unread;
    final initials = widget.name.split(' ').map((w) => w[0]).take(2).join();
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => hover = true),
      onExit: (_) => setState(() => hover = false),
      child: Container(
        color: hover ? K.g1 : K.g0,
        child: Row(children: [
          Container(width: 3, height: 72, color: u ? K.navy : K.g0.withAlpha(0)),
          const SizedBox(width: 17),
          Stack(clipBehavior: Clip.none, children: [
            CircleAvatar(radius: 20, backgroundColor: u ? K.g2 : K.g1,
                child: Text(initials, style: kt(13, 700, u ? K.g9 : K.g5))),
            Positioned(right: -4, bottom: -4, child: Container(
              width: 20, height: 20, alignment: Alignment.center,
              decoration: BoxDecoration(color: K.g0, shape: BoxShape.circle, border: Border.all(color: K.g2)),
              child: KIcon(alertIcon(widget.alert), size: 12, color: alertColor(widget.alert)),
            )),
          ]),
          const SizedBox(width: 14),
          Expanded(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(widget.name, style: kt(14, 700, u ? K.navy : K.g6)),
              const SizedBox(height: 2),
              Text(_what(widget.alert), style: kt(12.5, 500, u ? K.g7 : K.g5)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 18, top: 0),
            child: Text(widget.ago, style: kt(11.5, 500, K.g5)),
          ),
        ]),
      ),
    );
  }
}

/// Top-bar field look: hover/active turns white with a light-sky ring.
BoxDecoration _topFieldDeco(bool active) => BoxDecoration(
      color: active ? K.g0 : K.field,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: active ? K.accent : K.field, width: 2),
      boxShadow: active ? [BoxShadow(color: K.accent.withAlpha(0x66), blurRadius: 10)] : null,
    );

/// Patient search: type a name or MRN, pick from live matches in the current scope.
/// Enter applies the text as a table filter; picking a patient filters to that name.
class _SearchField extends StatefulWidget {
  const _SearchField({required this.width});
  final double width;
  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  final text = TextEditingController();
  final focus = FocusNode();
  final menu = MenuController();
  bool hover = false;

  @override
  void initState() {
    super.initState();
    focus.addListener(() => setState(() {}));
    text.addListener(() {
      setState(() {});
      text.text.trim().isEmpty || !focus.hasFocus ? menu.close() : menu.open();
    });
  }

  @override
  void dispose() {
    text.dispose();
    focus.dispose();
    super.dispose();
  }

  void _apply(String q) {
    menu.close();
    text.clear();
    focus.unfocus();
    if (q.trim().isEmpty) return;
    tableFilters.value = tableFilters.value.copyWith(search: q.trim());
    final ctx = patientsSectionKey.currentContext;
    if (ctx != null) Scrollable.ensureVisible(ctx, duration: const Duration(milliseconds: 350), curve: Curves.easeOutCubic, alignment: .02);
  }

  @override
  Widget build(BuildContext context) {
    final q = text.text.trim();
    final hits = q.isEmpty ? const <Patient>[] : patients.where((p) => TableFilters.matchesSearch(p, q)).take(6).toList();
    final active = hover || focus.hasFocus;
    return MenuAnchor(
      controller: menu,
      alignmentOffset: const Offset(0, 8),
      style: kMenuStyle(),
      consumeOutsideTap: false,
      menuChildren: [
        SizedBox(
          width: widget.width - 12,
          child: hits.isEmpty
              ? Padding(padding: const EdgeInsets.all(12), child: Text('No patients match “$q”', style: kt(13, 500, K.g6)))
              : Column(mainAxisSize: MainAxisSize.min, children: [
                  for (final p in hits) _SearchHit(p, q, onTap: () => _apply(p.name)),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                    child: Row(children: [
                      Text('Press Enter to show all matches', style: kt(12, 500, K.g5)),
                    ]),
                  ),
                ]),
        ),
      ],
      builder: (context, c, _) => MouseRegion(
        cursor: SystemMouseCursors.text,
        onEnter: (_) => setState(() => hover = true),
        onExit: (_) => setState(() => hover = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: widget.width,
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: _topFieldDeco(active),
          child: Row(children: [
            KIcon('search', size: 16, color: focus.hasFocus ? K.navy : K.g6),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: text,
                focusNode: focus,
                onSubmitted: _apply,
                cursorColor: K.navy,
                style: kt(14, 500, K.g9),
                decoration: InputDecoration(
                  isCollapsed: true,
                  border: InputBorder.none,
                  hintText: 'Find a patient by name or MRN',
                  hintStyle: kt(14, 400, K.g6),
                ),
              ),
            ),
            if (q.isNotEmpty)
              GestureDetector(
                onTap: text.clear,
                child: const MouseRegion(cursor: SystemMouseCursors.click, child: KIcon('xmark', size: 16, color: K.g6)),
              ),
          ]),
        ),
      ),
    );
  }
}

class _SearchHit extends StatefulWidget {
  const _SearchHit(this.p, this.q, {required this.onTap});
  final Patient p;
  final String q;
  final VoidCallback onTap;
  @override
  State<_SearchHit> createState() => _SearchHitState();
}

class _SearchHitState extends State<_SearchHit> {
  bool hover = false;
  @override
  Widget build(BuildContext context) {
    final p = widget.p;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => hover = true),
      onExit: (_) => setState(() => hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(color: hover ? K.g1 : K.g0, borderRadius: BorderRadius.circular(8)),
          child: Row(children: [
            _Initials(p.name.split(' ').map((w) => w[0]).take(2).join()),
            const SizedBox(width: 10),
            Expanded(child: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: kt(13.5, 600, K.g9))),
            Text('MRN ${p.mrn}', style: kt(12, 400, K.g6, mono: true)),
            if (p.flagged) ...[const SizedBox(width: 8), Container(width: 7, height: 7, decoration: const BoxDecoration(color: K.bad, shape: BoxShape.circle))],
          ]),
        ),
      ),
    );
  }
}
