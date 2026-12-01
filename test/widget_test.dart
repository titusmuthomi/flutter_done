import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tito_done/main.dart';

Future<void> addTodo(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(const Key('add_field')), text);
  await tester.tap(find.byKey(const Key('add_button')));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('shows empty state', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    expect(find.textContaining('Nothing to do yet'), findsOneWidget);
    expect(find.text('0 of 0 done'), findsOneWidget);
  });

  testWidgets('adds a todo and ignores blank input', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await addTodo(tester, '   ');
    expect(find.text('0 of 0 done'), findsOneWidget);

    await addTodo(tester, 'Buy milk');
    expect(find.text('Buy milk'), findsOneWidget);
    expect(find.text('0 of 1 done'), findsOneWidget);
  });

  testWidgets('toggle and filters', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await addTodo(tester, 'One');
    await addTodo(tester, 'Two');

    await tester.tap(find.text('One'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 2 done'), findsOneWidget);

    await tester.tap(find.byKey(const Key('filter_done')));
    await tester.pumpAndSettle();
    expect(find.text('One'), findsOneWidget);
    expect(find.text('Two'), findsNothing);

    await tester.tap(find.byKey(const Key('filter_active')));
    await tester.pumpAndSettle();
    expect(find.text('One'), findsNothing);
    expect(find.text('Two'), findsOneWidget);
  });

  testWidgets('search filters the list', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await addTodo(tester, 'Buy milk');
    await addTodo(tester, 'Call mum');

    await tester.enterText(find.byKey(const Key('search_field')), 'milk');
    await tester.pumpAndSettle();
    expect(find.text('Buy milk'), findsOneWidget);
    expect(find.text('Call mum'), findsNothing);
  });

  testWidgets('delete can be undone', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await addTodo(tester, 'Temp');

    await tester.tap(find.byIcon(Icons.delete));
    await tester.pumpAndSettle();
    expect(find.text('Temp'), findsNothing);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Temp'), findsOneWidget);
  });

  testWidgets('edit changes the text', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await addTodo(tester, 'Old');

    await tester.tap(find.byIcon(Icons.edit));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('edit_field')), 'New');
    await tester.tap(find.byKey(const Key('edit_save')));
    await tester.pumpAndSettle();
    expect(find.text('New'), findsOneWidget);
    expect(find.text('Old'), findsNothing);
  });

  testWidgets('todos persist across app restarts', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await addTodo(tester, 'Remember me');

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    expect(find.text('Remember me'), findsOneWidget);
  });
}
