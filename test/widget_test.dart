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
  });
}
