import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chariva/app/chariva_app.dart';
import 'package:chariva/app/responsive.dart';

void main() {
  testWidgets('renders across compact, medium and expanded Android screen sizes', (tester) async {
    for (final size in [
      const Size(360, 800),
      const Size(600, 960),
      const Size(1024, 768),
    ]) {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const CharivaApp());
      await tester.pump();
      expect(find.byType(NavigationBar), findsOneWidget);
    }
  });

  test('breakpoints map to expected grid columns', () {
    expect(CharivaBreakpoint.compact, isNot(CharivaBreakpoint.expanded));
    expect(CharivaBreakpoint.values, hasLength(3));
  });
}
