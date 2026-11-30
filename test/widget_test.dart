import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kimia_dashboard/main.dart';
import 'package:kimia_dashboard/home/table_config.dart';
import 'package:kimia_dashboard/data/demo_data.dart';

void main() {
  setUpAll(() async {
    // Load the real fonts so fixed-width columns measure as in the app.
    for (final f in ['PlusJakartaSans', 'FiraCode']) {
      await (FontLoader(f)..addFont(rootBundle.load('assets/fonts/$f.ttf'))).load();
    }
  });
  testWidgets('dashboard shell renders', (tester) async {
    // Test fonts render every glyph as a full square, so text is wider than in the app.
    tester.view.physicalSize = const Size(2560, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const KimiaApp());
    expect(find.text('KIMIA'), findsOneWidget);
    expect(find.text('Good morning, Jordan'), findsOneWidget);
    expect(find.text('Adherence'), findsOneWidget);
    expect(find.text('RTM cycles'), findsOneWidget);
    expect(find.text('MRN 100482'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Adherence range dropdown switches the chart to 30 days.
    await tester.tap(find.text('Last 7 days'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Last 30 days'));
    await tester.pumpAndSettle();
    expect(find.text('Last 30 days'), findsOneWidget);

    // Filters modal: cycle-end filter narrows the table.
    await tester.tap(find.text('Filter'));
    await tester.pumpAndSettle();
    expect(find.text('Billing status'), findsNWidgets(2)); // category + section title
    await tester.tap(find.text('Cycle ends within').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next 7 days'));
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(find.text('2 of 9 match'), findsOneWidget);

    // Columns modal.
    await tester.tap(find.text('Columns'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('From requirements').first);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Onboard date', findRichText: true));
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(find.text('07/14/2026'), findsOneWidget);

    // Summary click filters the table and shows a removable chip.
    tableFilters.value = const TableFilters();
    await tester.pumpAndSettle();
    await tester.tap(find.text('At risk'));
    await tester.pumpAndSettle();
    expect(find.text('2 of 9 match'), findsOneWidget);
    expect(find.byTooltip('Remove filter'), findsOneWidget);
    await tester.tap(find.byTooltip('Remove filter'));
    await tester.pumpAndSettle();
    expect(find.text('9 in your caseload'), findsOneWidget);

    // Scope menu lists physiotherapists.
    await tester.tap(find.text('My patients'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clinic-wide'));
    await tester.pumpAndSettle();
    expect(find.text('Clinic-wide'), findsOneWidget);
    expect(find.text('50 across the clinic'), findsOneWidget);
    await tester.tap(find.text('Clinic-wide'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Priya Shah, PT'));
    await tester.pumpAndSettle();
    expect(find.text("12 in Priya's caseload"), findsOneWidget);

    // Search: typing shows matches; picking one filters the table.
    final first = patients.last.name.split(' ').first;
    await tester.enterText(find.byType(TextField), first);
    await tester.pumpAndSettle();
    expect(find.text('Press Enter to show all matches'), findsOneWidget);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('Search: $first'), findsOneWidget);

    // Sidebar collapse hides the labels.
    await tester.tap(find.byTooltip('Collapse menu'));
    await tester.pumpAndSettle();
    expect(find.text('Exercise library'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
