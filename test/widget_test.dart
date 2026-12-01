import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tito_done/main.dart';

void main() {
  testWidgets('Add, toggle and delete a todo', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('All ToDos'), findsOneWidget);
    expect(find.text('Buy milk'), findsNothing);

    await tester.enterText(find.byType(TextField).last, 'Buy milk');
    await tester.tap(find.text('+'));
    await tester.pump();

    expect(find.text('Buy milk'), findsOneWidget);

    await tester.tap(find.text('Buy milk'));
    await tester.pump();
    expect(find.byIcon(Icons.check_box), findsWidgets);

    await tester.enterText(find.byType(TextField).first, 'milk');
    await tester.pump();
    expect(find.text('Buy milk'), findsOneWidget);
    expect(find.text('This App'), findsNothing);
  });
}
