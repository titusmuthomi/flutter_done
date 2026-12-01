import 'package:flutter/material.dart';
import 'package:tito_done/model/todo.dart';
import 'package:tito_done/utils/date_format.dart';

/// Result returned by [showEditDialog].
class TodoEdit {
  final String text;
  final String category;
  final DateTime? dueDate;
  const TodoEdit(this.text, this.category, this.dueDate);
}

Future<TodoEdit?> showEditDialog(BuildContext context, ToDo todo) {
  return showDialog<TodoEdit>(
    context: context,
    builder: (_) => _EditDialog(todo: todo),
  );
}

class _EditDialog extends StatefulWidget {
  final ToDo todo;
  const _EditDialog({required this.todo});

  @override
  State<_EditDialog> createState() => _EditDialogState();
}

class _EditDialogState extends State<_EditDialog> {
  late final TextEditingController _controller;
  late String _category;
  DateTime? _due;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.todo.todoText);
    _category = widget.todo.category;
    _due = widget.todo.dueDate;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _due ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 10),
    );
    if (picked != null) setState(() => _due = picked);
  }

  void _save() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    Navigator.of(context).pop(TodoEdit(text, _category, _due));
  }

  @override
  Widget build(BuildContext context) {
    final categories = {...todoCategories, _category}.toList();
    return AlertDialog(
      title: const Text('Edit ToDo'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            key: const Key('edit_field'),
            controller: _controller,
            autofocus: true,
            onSubmitted: (_) => _save(),
            decoration: const InputDecoration(labelText: 'Task'),
          ),
          const SizedBox(height: 12),
          DropdownButton<String>(
            isExpanded: true,
            value: _category,
            items: [
              for (final c in categories)
                DropdownMenuItem(value: c, child: Text(c)),
            ],
            onChanged: (v) => setState(() => _category = v ?? _category),
          ),
          Row(
            children: [
              Expanded(
                child: Text(_due == null ? 'No due date' : formatDate(_due!)),
              ),
              TextButton(onPressed: _pickDate, child: const Text('Pick date')),
              if (_due != null)
                IconButton(
                  tooltip: 'Clear date',
                  icon: const Icon(Icons.clear),
                  onPressed: () => setState(() => _due = null),
                ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          key: const Key('edit_save'),
          onPressed: _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
