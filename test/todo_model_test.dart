import 'package:flutter_test/flutter_test.dart';
import 'package:tito_done/model/todo.dart';

void main() {
  test('toJson/fromJson round trip', () {
    final t = ToDo(
      id: '1',
      todoText: 'Write tests',
      isDone: true,
      category: 'Work',
      dueDate: DateTime(2026, 3, 5),
    );
    final copy = ToDo.fromJson(t.toJson());
    expect(copy.id, '1');
    expect(copy.todoText, 'Write tests');
    expect(copy.isDone, isTrue);
    expect(copy.category, 'Work');
    expect(copy.dueDate, DateTime(2026, 3, 5));
  });

  test('fromJson tolerates missing and malformed fields', () {
    final t = ToDo.fromJson({'text': 'x', 'dueDate': 'garbage'});
    expect(t.todoText, 'x');
    expect(t.isDone, isFalse);
    expect(t.category, todoCategories.first);
    expect(t.dueDate, isNull);
    expect(t.id, isNotEmpty);
  });

  test('isOverdue only for past, unfinished items', () {
    final now = DateTime(2026, 6, 10, 15);
    expect(ToDo(id: 'a', todoText: 't').isOverdue(now), isFalse);
    expect(
        ToDo(id: 'a', todoText: 't', dueDate: DateTime(2026, 6, 9))
            .isOverdue(now),
        isTrue);
    expect(
        ToDo(id: 'a', todoText: 't', dueDate: DateTime(2026, 6, 10))
            .isOverdue(now),
        isFalse);
    expect(
        ToDo(id: 'a', todoText: 't', isDone: true, dueDate: DateTime(2026, 6, 9))
            .isOverdue(now),
        isFalse);
  });
}
