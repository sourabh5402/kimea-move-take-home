import 'package:flutter/material.dart';
import 'theme/tokens.dart';
import 'widgets/icon.dart';
import 'home/home_body.dart';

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
  @override
  Widget build(BuildContext context) => SizedBox(
        height: 70,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Row(children: [
            Container(width: 22, height: 22, decoration: BoxDecoration(color: K.accent, borderRadius: BorderRadius.circular(6))),
            const SizedBox(width: 10),
            const Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('KIMIA', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16, letterSpacing: 1.5)),
              Text('Move RTM', style: TextStyle(color: K.shellTx, fontSize: 11, fontWeight: FontWeight.w500)),
            ]),
            const SizedBox(width: 16),
            _CollapseButton(collapsed: collapsed, onTap: onToggle),
            const Spacer(),
            _field(width: 420, child: const Row(children: [
              KIcon('search', size: 16, color: K.g6),
              SizedBox(width: 8),
              Flexible(child: Text('Find a patient by name or MRN', overflow: TextOverflow.ellipsis, maxLines: 1, style: TextStyle(color: K.g6, fontSize: 14))),
            ])),
            const SizedBox(width: 16),
            _field(child: const Row(children: [
              Text('My patients', style: TextStyle(color: Color(0xFF111C38), fontWeight: FontWeight.w700, fontSize: 14)),
              SizedBox(width: 8),
              KIcon('nav-arrow-down', size: 14, color: Color(0xFF111C38)),
            ])),
            const Spacer(),
            Stack(clipBehavior: Clip.none, children: [
              _field(child: const KIcon('bell', size: 16, color: Color(0xFF111C38))),
              Positioned(right: -6, top: -6, child: Container(
                width: 19, height: 19, alignment: Alignment.center,
                decoration: const BoxDecoration(color: K.pink, shape: BoxShape.circle),
                child: const Text('1', style: TextStyle(fontFamily: K.mono, color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)))),
            ]),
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
      );

  static Widget _field({double? width, required Widget child}) => Container(
        width: width, height: 38, padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(color: K.field, borderRadius: BorderRadius.circular(12)),
        alignment: Alignment.centerLeft, child: child);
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
              decoration: BoxDecoration(color: hover ? K.shell2 : Colors.transparent, borderRadius: BorderRadius.circular(10)),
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
          child: const Row(children: [
            Text('Good morning, Jordan', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: K.g9)),
            SizedBox(width: 10),
            Text("Here's how your patients are doing today", style: TextStyle(color: K.g6, fontSize: 14.5)),
            Spacer(),
            Text('11/27/2026', style: TextStyle(fontFamily: K.mono, color: K.g6, fontSize: 13)),
          ]),
        ),
        Container(height: 1, color: K.g3),
        const Expanded(child: HomeBody()),
      ]);
}
