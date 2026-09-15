import 'package:flutter_test/flutter_test.dart';

import 'package:cresco_message/app/app.dart';

void main() {
  testWidgets('CRESCO Message app loads', (WidgetTester tester) async {
    await tester.pumpWidget(const CrescoMessageApp());

    expect(find.text('CRESCO Message'), findsOneWidget);
  });
}