import 'package:flutter/material.dart';
import '../theme/tokens.dart';
import 'icon.dart';

/// Pill dropdown (32 high, radius 12, g3 border) with a white menu. Used for the Adherence controls.
class KDropdown<T> extends StatefulWidget {
  const KDropdown({super.key, required this.value, required this.options, required this.label, required this.onChanged, this.icon});
  final T value;
  final List<T> options;
  final String Function(T) label;
  final ValueChanged<T> onChanged;
  final String? icon;
  @override
  State<KDropdown<T>> createState() => _KDropdownState<T>();
}

class _KDropdownState<T> extends State<KDropdown<T>> {
  final controller = MenuController();
  bool hover = false;

  @override
  Widget build(BuildContext context) => MenuAnchor(
        controller: controller,
        alignmentOffset: const Offset(0, 6),
        style: MenuStyle(
          backgroundColor: const WidgetStatePropertyAll(K.g0),
          surfaceTintColor: const WidgetStatePropertyAll(K.g0),
          elevation: const WidgetStatePropertyAll(0),
          padding: const WidgetStatePropertyAll(EdgeInsets.all(6)),
          shape: WidgetStatePropertyAll(RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12), side: const BorderSide(color: K.g3))),
          shadowColor: WidgetStatePropertyAll(K.shell.withAlpha(0x2E)),
        ),
        menuChildren: [
          for (final o in widget.options)
            _Item(
              label: widget.label(o),
              selected: o == widget.value,
              onTap: () {
                controller.close();
                widget.onChanged(o);
              },
            ),
        ],
        builder: (context, c, _) => MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => hover = true),
          onExit: (_) => setState(() => hover = false),
          child: GestureDetector(
            onTap: () => c.isOpen ? c.close() : c.open(),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              height: 32,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: hover || c.isOpen ? K.g1 : K.g0,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: c.isOpen ? K.g4 : K.g3),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                if (widget.icon != null) ...[KIcon(widget.icon!, size: 14, color: K.g6), const SizedBox(width: 7)],
                Text(widget.label(widget.value), style: kt(13, 600, K.g9)),
                const SizedBox(width: 8),
                const KIcon('nav-arrow-down', size: 14, color: K.g9),
              ]),
            ),
          ),
        ),
      );
}

class _Item extends StatefulWidget {
  const _Item({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  State<_Item> createState() => _ItemState();
}

class _ItemState extends State<_Item> {
  bool hover = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => hover = true),
        onExit: (_) => setState(() => hover = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: Container(
            constraints: const BoxConstraints(minWidth: 168),
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(color: hover ? K.g1 : K.g0, borderRadius: BorderRadius.circular(8)),
            child: Row(children: [
              Expanded(child: Text(widget.label, style: kt(13.5, widget.selected ? 600 : 500, K.g9))),
              const SizedBox(width: 12),
              SizedBox(width: 14, child: widget.selected ? const KIcon('check', size: 14, color: K.navy) : null),
            ]),
          ),
        ),
      );
}
