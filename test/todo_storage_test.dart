import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tito_done/model/todo.dart';
import 'package:tito_done/services/todo_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('load returns empty list when nothing is stored', () async {
    SharedPreferences.setMockInitialValues({});
    expect(await TodoStorage().load(), isEmpty);
  });

  test('save then load preserves items', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = TodoStorage();
    await storage.save([
      ToDo(id: '1', todoText: 'a'),
      ToDo(id: '2', todoText: 'b', isDone: true, category: 'Work'),
    ]);
    final loaded = await storage.load();
    expect(loaded.map((t) => t.todoText), ['a', 'b']);
    expect(loaded[1].isDone, isTrue);
    expect(loaded[1].category, 'Work');
  });

  test('corrupt data yields an empty list', () async {
    SharedPreferences.setMockInitialValues({TodoStorage.storageKey: '{not json'});
    expect(await TodoStorage().load(), isEmpty);
  });
}
