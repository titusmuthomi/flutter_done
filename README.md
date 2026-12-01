# tito_done

A small, offline ToDo app built with Flutter. Tasks are stored on the device
and are still there the next time you open the app.

## Features

- Add tasks (Enter key or the `+` button); blank input is ignored.
- Tap a task to mark it done or not done.
- Edit a task's text, category and due date with the pencil icon.
- Delete a task and undo the deletion from the snackbar.
- Filter by All / Active / Done, and search by text.
- Categories (General, Work, Personal, Shopping) and optional due dates;
  unfinished tasks past their due date are shown as overdue.
- "Clear completed" in the top-left menu.
- Persistence via `shared_preferences` (JSON under the key `todos_v1`).
  Corrupt stored data is ignored and the app starts with an empty list.

## Project layout

```
lib/
  main.dart                  App entry point
  constants/colors.dart      Colour palette
  model/todo.dart            ToDo model, categories, JSON (de)serialisation
  services/todo_storage.dart Load/save the list with shared_preferences
  utils/date_format.dart     Small date formatter
  screens/home.dart          Main screen: list, filters, search, add bar
  widgets/todo_item.dart     A single list row
  widgets/todo_dialog.dart   Edit dialog
assets/images/               Image assets (declared in pubspec.yaml)
test/                        Model, storage and widget tests
```

## Known limitations

- Android release builds are signed with the debug key. Publishing needs
  the owner's own keystore and signing config, which cannot be supplied here.
  The application/bundle ID is `com.titusmuthomi.titodone` on every platform.
- Data is stored locally only (no sync or accounts); list order is
  newest first and there is no manual reordering.
- `linux/flutter/CMakeLists.txt` and `windows/flutter/CMakeLists.txt` contain
  a TODO comment owned by the Flutter tool, which regenerates those files.
- `pubspec.lock` predates the `shared_preferences` dependency until
  `flutter pub get` is run.
- The code was written without a Flutter SDK available, so run
  `flutter analyze` and `flutter test` before relying on it.

## Getting started

Requires the Flutter SDK (Dart >= 2.19.2 < 3.0.0).

```
flutter pub get
flutter run
flutter test
flutter analyze
```

Note: `shared_preferences` was added to `pubspec.yaml`; run `flutter pub get`
to refresh `pubspec.lock`.

## Testing

- `test/todo_model_test.dart`: JSON round trip, tolerant parsing, overdue logic.
- `test/todo_storage_test.dart`: persistence, empty and corrupt storage.
- `test/widget_test.dart`: empty state, add, blank input, toggle, filters,
  search, delete with undo, edit, and persistence across restarts.
