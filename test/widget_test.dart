import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kimia_dashboard/main.dart';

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

    // Columns / Filters modal: opens on either tab and switches between them.
    await tester.tap(find.text('Filter'));
    await tester.pumpAndSettle();
    expect(find.text('Billing status'), findsOneWidget);
    await tester.tap(find.text('Columns').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('Communication time', findRichText: true), findsOneWidget);
    await tester.tap(find.textContaining('Onboard date', findRichText: true));
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(find.text('09/02/2026'), findsOneWidget);

    // Sidebar collapse hides the labels.
    await tester.tap(find.byTooltip('Collapse menu'));
    await tester.pumpAndSettle();
    expect(find.text('Exercise library'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
