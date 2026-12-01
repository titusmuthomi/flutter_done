/// Categories a todo can belong to. The first entry is the default.
const List<String> todoCategories = ['General', 'Work', 'Personal', 'Shopping'];

class ToDo {
  final String id;
  String todoText;
  bool isDone;
  String category;
  DateTime? dueDate;

  ToDo({
    required this.id,
    required this.todoText,
    this.isDone = false,
    this.category = 'General',
    this.dueDate,
  });

  /// True when the item has a due date before today and is not yet done.
  bool isOverdue(DateTime now) {
    final due = dueDate;
    if (due == null || isDone) return false;
    final today = DateTime(now.year, now.month, now.day);
    return DateTime(due.year, due.month, due.day).isBefore(today);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': todoText,
        'isDone': isDone,
        'category': category,
        'dueDate': dueDate?.toIso8601String(),
      };

  /// Tolerant parser: missing or malformed fields fall back to defaults.
  factory ToDo.fromJson(Map<String, dynamic> json) {
    final due = json['dueDate'];
    final category = json['category'];
    return ToDo(
      id: (json['id'] ?? DateTime.now().microsecondsSinceEpoch).toString(),
      todoText: (json['text'] ?? '').toString(),
      isDone: json['isDone'] == true,
      category: category is String && category.isNotEmpty
          ? category
          : todoCategories.first,
      dueDate: due is String ? DateTime.tryParse(due) : null,
    );
  }
}
