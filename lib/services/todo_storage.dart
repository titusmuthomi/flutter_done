import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:tito_done/model/todo.dart';

/// Persists the todo list as JSON in shared preferences.
class TodoStorage {
  static const String storageKey = 'todos_v1';

  Future<List<ToDo>> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(storageKey);
      if (raw == null || raw.isEmpty) return [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map>()
          .map((m) => ToDo.fromJson(Map<String, dynamic>.from(m)))
          .where((t) => t.todoText.isNotEmpty)
          .toList();
    } catch (_) {
      // Corrupt or unavailable storage: start with an empty list.
      return [];
    }
  }

  Future<void> save(List<ToDo> todos) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
          storageKey, jsonEncode(todos.map((t) => t.toJson()).toList()));
    } catch (_) {
      // Ignore write failures; the in-memory list stays usable.
    }
  }
}
