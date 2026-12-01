import 'package:flutter/material.dart';
import 'package:tito_done/constants/colors.dart';
import 'package:tito_done/model/todo.dart';
import 'package:tito_done/utils/date_format.dart';

class ToDoItem extends StatelessWidget {
  final ToDo todo;
  final void Function(ToDo todo) onToDoChanged;
  final void Function(ToDo todo) onEditItem;
  final void Function(ToDo todo) onDeleteItem;

  const ToDoItem({
    super.key,
    required this.todo,
    required this.onToDoChanged,
    required this.onEditItem,
    required this.onDeleteItem,
  });

  @override
  Widget build(BuildContext context) {
    final overdue = todo.isOverdue(DateTime.now());
    final due = todo.dueDate;
    final subtitle = [
      todo.category,
      if (due != null) 'Due ${formatDate(due)}',
    ].join(' - ');

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: () => onToDoChanged(todo),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        tileColor: Colors.white,
        leading: Icon(
          todo.isDone ? Icons.check_box : Icons.check_box_outline_blank,
          color: tdBlue,
        ),
        title: Text(
          todo.todoText,
          style: TextStyle(
            fontSize: 16,
            color: tdBlack,
            decoration: todo.isDone ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text(
          overdue ? '$subtitle (overdue)' : subtitle,
          style: TextStyle(
            fontSize: 12,
            color: overdue ? tdRed : tdGrey,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Edit',
              icon: const Icon(Icons.edit, color: tdBlue, size: 20),
              onPressed: () => onEditItem(todo),
            ),
            IconButton(
              tooltip: 'Delete',
              icon: const Icon(Icons.delete, color: tdRed, size: 20),
              onPressed: () => onDeleteItem(todo),
            ),
          ],
        ),
      ),
    );
  }
}
