import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../widgets/icon.dart';
import 'phone_tokens.dart';

/// An exercise from today's session (fictional demo data).
class SessionExercise {
  const SessionExercise(this.name, this.sets, {this.markedInSet});
  final String name;
  final int sets;

  /// Set number where the patient marked low confidence during the session, if any.
  final int? markedInSet;
}

const sessionExercises = [
  SessionExercise('Heel slides', 3),
  SessionExercise('Quad sets', 3),
  SessionExercise('Wall slides', 3, markedInSet: 2),
  SessionExercise('Straight leg raise', 3),
  SessionExercise('Mini squats', 3),
];

/// Bottom sheet listing every exercise from this session. The patient ticks the
/// ones they felt less confident about; Save replaces the list on the result screen.
/// Drawn inside the phone (not a route) so it stays within the prototype frame.
class ConfidenceSheet extends StatefulWidget {
  const ConfidenceSheet({
    super.key,
    required this.open,
    required this.selected,
    required this.onClose,
    required this.onSave,
  });
  final bool open;
  final Set<String> selected;
  final VoidCallback onClose;
  final ValueChanged<Set<String>> onSave;
  @override
  State<ConfidenceSheet> createState() => _ConfidenceSheetState();
}

class _ConfidenceSheetState extends State<ConfidenceSheet> {
  late Set<String> _draft = {...widget.selected};
  double _drag = 0;

  @override
  void didUpdateWidget(ConfidenceSheet old) {
    super.didUpdateWidget(old);
    // Each time the sheet opens, start from the list as it is on the screen.
    if (widget.open && !old.open) {
      _draft = {...widget.selected};
      _drag = 0;
    }
  }

  void _toggle(String name) {
    HapticFeedback.selectionClick();
    setState(() => _draft.contains(name) ? _draft.remove(name) : _draft.add(name));
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.of(context).disableAnimations;
    final dur = still ? Duration.zero : const Duration(milliseconds: 320);
    final changed = !(_draft.length == widget.selected.length && _draft.containsAll(widget.selected));
    return IgnorePointer(
      ignoring: !widget.open,
      child: Stack(
        children: [
          // Scrim: tap to close without saving.
          Positioned.fill(
            child: GestureDetector(
              onTap: widget.onClose,
              child: AnimatedOpacity(
                opacity: widget.open ? 1 : 0,
                duration: dur,
                child: ColoredBox(color: P.ink.withValues(alpha: .38)),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: AnimatedSlide(
              offset: Offset(0, widget.open ? 0 : 1.05),
              duration: dur,
              curve: P.ease,
              child: Transform.translate(
                offset: Offset(0, _drag),
                child: Semantics(
                  scopesRoute: true,
                  namesRoute: true,
                  explicitChildNodes: true,
                  label: 'Exercises you felt less confident about',
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
                    decoration: BoxDecoration(
                      color: P.cream,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                      boxShadow: [
                        BoxShadow(color: P.ink.withValues(alpha: .18), blurRadius: 30, offset: const Offset(0, -8)),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Grab handle: drag down to close.
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onVerticalDragUpdate: (d) => setState(() => _drag = (_drag + d.delta.dy).clamp(0, 400)),
                          onVerticalDragEnd: (d) {
                            if (_drag > 90 || d.velocity.pixelsPerSecond.dy > 600) {
                              widget.onClose();
                            } else {
                              setState(() => _drag = 0);
                            }
                          },
                          child: SizedBox(
                            height: 28,
                            child: Center(
                              child: Container(
                                width: 40,
                                height: 5,
                                decoration: BoxDecoration(color: P.line2, borderRadius: BorderRadius.circular(3)),
                              ),
                            ),
                          ),
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Which felt less confident?',
                                    style: pt(21, 700, P.ink, spacing: -.01, height: 1.25),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Tick any exercise that felt unsure or hard. Your therapist will review them.',
                                    style: pt(14, 400, P.ink3, height: 1.4),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Semantics(
                              button: true,
                              label: 'Close',
                              child: GestureDetector(
                                onTap: widget.onClose,
                                child: MouseRegion(
                                  cursor: SystemMouseCursors.click,
                                  child: Container(
                                    width: 40,
                                    height: 40,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: P.card,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: P.line),
                                    ),
                                    child: const KIcon('xmark', size: 20, color: P.ink2),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(
                          decoration: BoxDecoration(
                            color: P.card,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: P.line),
                          ),
                          child: Column(
                            children: [
                              for (final (i, e) in sessionExercises.indexed) ...[
                                if (i > 0)
                                  const Divider(height: 1, thickness: 1, indent: 16, endIndent: 16, color: P.line),
                                _ExerciseRow(exercise: e, on: _draft.contains(e.name), onTap: () => _toggle(e.name)),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          height: 56,
                          child: FilledButton(
                            onPressed: () => widget.onSave({..._draft}),
                            style: FilledButton.styleFrom(
                              backgroundColor: P.acc,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                            child: Text(changed ? 'Save changes' : 'Done', style: pt(16.5, 600, Colors.white)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One exercise: a large tap target (56 px) with the same amber check as the result card.
class _ExerciseRow extends StatelessWidget {
  const _ExerciseRow({required this.exercise, required this.on, required this.onTap});
  final SessionExercise exercise;
  final bool on;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    checked: on,
    label: exercise.name,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: 56,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ExcludeSemantics(
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: on ? P.amberBox : P.card,
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(color: on ? P.amberBox : P.noneBorder, width: 1.5),
                  ),
                  child: on ? const Icon(Icons.check_rounded, size: 17, color: Colors.white) : null,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(exercise.name, style: pt(15.5, 600, P.ink)),
                      if (exercise.markedInSet != null)
                        Text.rich(
                          TextSpan(
                            style: pt(12, 500, P.ink3),
                            children: [
                              const TextSpan(text: 'You marked it in set '),
                              TextSpan(text: '${exercise.markedInSet}', style: pt(12, 500, P.ink3, num: true)),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                Text('${exercise.sets}', style: pt(13, 600, P.ink2, num: true)),
                const SizedBox(width: 4),
                Text('sets', style: pt(13, 500, P.ink3)),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
