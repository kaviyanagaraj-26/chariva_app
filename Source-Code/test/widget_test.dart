import 'package:flutter_test/flutter_test.dart';

import 'package:chariva/app/chariva_app.dart';

void main() {
  testWidgets('CHARIVA shell renders bottom navigation', (tester) async {
    await tester.pumpWidget(const CharivaApp());
    expect(find.text('Characters'), findsOneWidget);
    expect(find.text('About'), findsOneWidget);
  });
}
