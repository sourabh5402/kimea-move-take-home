import 'dart:js_interop';

import 'package:flutter/material.dart';

import 'phone/pain_screen.dart';
import 'phone/phone_parts.dart';
import 'phone/phone_tokens.dart';
import 'phone/result_screen.dart';

/// Patient phone app: the session-end flow (Pain check → Result).
/// Run with `flutter run -d chrome -t lib/main_phone.dart`.
void main() => runApp(const KimiaPhoneApp());

class KimiaPhoneApp extends StatelessWidget {
  const KimiaPhoneApp({super.key, this.initialPain, this.startOnResult = false});
  final int? initialPain;
  final bool startOnResult;
  @override
  Widget build(BuildContext context) {
    // ?result shows the result screen directly; ?p=7 sets the starting pain score.
    final q = Uri.base.queryParameters;
    return MaterialApp(
      title: 'Kimia Move RTM',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: P.text, scaffoldBackgroundColor: const Color(0xFFE9E4DC), useMaterial3: true),
      home: PhoneFrame(
        child: SessionEndFlow(
          initialPain: int.tryParse(q['p'] ?? '')?.clamp(0, 10) ?? initialPain,
          startOnResult: startOnResult || q.containsKey('result'),
        ),
      ),
    );
  }
}

/// On a wide screen, show the app inside a 390 × 844 phone; on a phone, fill it.
class PhoneFrame extends StatelessWidget {
  const PhoneFrame({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    if (size.width < 500) {
      // Real phone: scale the 390-wide design so it never needs more than 830 pt of
      // height, and widen the layout to fill the screen edge to edge.
      return Scaffold(
        backgroundColor: P.cream,
        body: LayoutBuilder(
          builder: (context, c) {
            final s = (c.maxWidth / 390 < c.maxHeight / 830 ? c.maxWidth / 390 : c.maxHeight / 830).clamp(.5, 1.15);
            return FittedBox(
              fit: BoxFit.fill,
              child: SizedBox(
                width: c.maxWidth / s,
                height: c.maxHeight / s,
                child: PhoneChrome(fake: false, child: child),
              ),
            );
          },
        ),
      );
    }
    return Scaffold(
      body: Center(
        child: FittedBox(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Container(
              width: 390,
              height: 844,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: P.cream,
                borderRadius: BorderRadius.circular(44),
                boxShadow: [
                  BoxShadow(
                    color: P.ink.withValues(alpha: .35),
                    offset: const Offset(0, 30),
                    blurRadius: 60,
                    spreadRadius: -30,
                  ),
                  BoxShadow(color: P.ink.withValues(alpha: .06), spreadRadius: 1),
                ],
              ),
              child: Stack(
                children: [
                  Positioned.fill(child: child),
                  // Home indicator
                  Positioned(
                    bottom: 8,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        width: 134,
                        height: 5,
                        decoration: BoxDecoration(color: P.ink, borderRadius: BorderRadius.circular(3)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// After "Saved" the result screen slides in from the right and the pain screen
/// shifts 30% left behind it. Back, Edit and Back home return to the pain screen.
class SessionEndFlow extends StatefulWidget {
  const SessionEndFlow({super.key, this.initialPain, this.startOnResult = false});

  /// Null: nothing preselected on the pain screen.
  final int? initialPain;
  final bool startOnResult;
  @override
  State<SessionEndFlow> createState() => _SessionEndFlowState();
}

class _SessionEndFlowState extends State<SessionEndFlow> {
  // Opening straight on the result screen needs a score; use 3 for the demo.
  late int? _pain = widget.initialPain ?? (widget.startOnResult ? 3 : null);
  late bool _result = widget.startOnResult;

  void _back() {
    setState(() => _result = false);
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.of(context).disableAnimations;
    final dur = still ? Duration.zero : const Duration(milliseconds: 450);
    // Browser top bar follows the hero; the bottom follows the page.
    final top = _result ? P.hero : (_pain == null ? P.heroNeutral : painTint(_pain! / 10));
    WidgetsBinding.instance.addPostFrameCallback((_) => tintBrowser(top, P.cream));
    return ClipRect(
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedSlide(
              offset: Offset(_result ? -.3 : 0, 0),
              duration: dur,
              curve: P.ease,
              child: ExcludeSemantics(
                excluding: _result,
                child: PainScreen(
                  score: _pain,
                  onScore: (v) => setState(() => _pain = v),
                  onSaved: () => setState(() => _result = true),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: AnimatedSlide(
              offset: Offset(_result ? 0 : 1, 0),
              duration: dur,
              curve: P.ease,
              child: ExcludeSemantics(
                excluding: !_result,
                child: ResultScreen(
                  pain: _pain ?? 0,
                  arrived: _result,
                  onBack: _back,
                  onEditPain: _back,
                  onHome: _back,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tints the browser's top bar and bottom area to match the screen (see web/index.html).
@JS('kimiaTint')
external void _kimiaTint(JSString top, JSString bottom);

String _hex(Color c) => '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

void tintBrowser(Color top, Color bottom) {
  try {
    _kimiaTint(_hex(top).toJS, _hex(bottom).toJS);
  } catch (_) {}
}
