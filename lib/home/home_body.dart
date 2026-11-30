import 'package:flutter/material.dart';
import '../theme/tokens.dart';
import 'adherence_section.dart';
import 'patients_table.dart';
import 'summary_column.dart';

/// Figma "Main": padding 20/32/48/32, gap 28: overview, divider, patients.
class HomeBody extends StatelessWidget {
  const HomeBody({super.key});
  static const designWidth = 1192.0; // Figma sheet width; narrower windows scroll sideways

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        final body = _content();
        if (c.maxWidth >= designWidth) return body;
        return Scrollbar(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(width: designWidth, height: c.maxHeight, child: body),
          ),
        );
      });

  Widget _content() => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(32, 20, 32, 48),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const Expanded(child: AdherenceSection()),
              Container(width: 1, color: K.g3),
              const SummaryColumn(),
            ]),
          ),
          const SizedBox(height: 28),
          Container(height: 1, color: K.g3),
          const SizedBox(height: 28),
          const PatientsSection(),
        ]),
      );
}
