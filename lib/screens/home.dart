import 'package:flutter/material.dart';
import 'package:tito_done/constants/colors.dart';
import 'package:tito_done/model/todo.dart';
import 'package:tito_done/services/todo_storage.dart';
import 'package:tito_done/utils/date_format.dart';
import 'package:tito_done/widgets/todo_dialog.dart';
import 'package:tito_done/widgets/todo_item.dart';

enum TodoFilter { all, active, done }

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final _storage = TodoStorage();
  final _addToDoController = TextEditingController();

  List<ToDo> _todos = [];
  bool _loaded = false;
  String _query = '';
  TodoFilter _filter = TodoFilter.all;
  String _newCategory = todoCategories.first;
  DateTime? _newDue;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _addToDoController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final loaded = await _storage.load();
    if (!mounted) return;
    setState(() {
      _todos = loaded;
      _loaded = true;
    });
  }

  void _persist() => _storage.save(_todos);

  /// Items matching the current filter and search, newest first.
  List<ToDo> get _visible {
    final q = _query.trim().toLowerCase();
    return _todos.reversed.where((t) {
      if (_filter == TodoFilter.active && t.isDone) return false;
      if (_filter == TodoFilter.done && !t.isDone) return false;
      return q.isEmpty || t.todoText.toLowerCase().contains(q);
    }).toList();
  }

  void _toggle(ToDo todo) {
    setState(() => todo.isDone = !todo.isDone);
    _persist();
  }

  void _delete(ToDo todo) {
    final index = _todos.indexOf(todo);
    if (index < 0) return;
    setState(() => _todos.removeAt(index));
    _persist();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('Deleted "${todo.todoText}"'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            if (!mounted) return;
            setState(() => _todos.insert(
                index > _todos.length ? _todos.length : index, todo));
            _persist();
          },
        ),
      ));
  }

  Future<void> _edit(ToDo todo) async {
    final result = await showEditDialog(context, todo);
    if (result == null || !mounted) return;
    setState(() {
      todo.todoText = result.text;
      todo.category = result.category;
      todo.dueDate = result.dueDate;
    });
    _persist();
  }

  void _add(String text) {
    text = text.trim();
    if (text.isEmpty) return;
    setState(() {
      _todos.add(ToDo(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        todoText: text,
        category: _newCategory,
        dueDate: _newDue,
      ));
      _newDue = null;
    });
    _addToDoController.clear();
    _persist();
  }

  void _clearCompleted() {
    if (!_todos.any((t) => t.isDone)) return;
    setState(() => _todos.removeWhere((t) => t.isDone));
    _persist();
  }

  Future<void> _pickNewDue() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _newDue ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 10),
    );
    if (picked != null && mounted) setState(() => _newDue = picked);
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visible;
    final doneCount = _todos.where((t) => t.isDone).length;

    return Scaffold(
      backgroundColor: tdBGColor,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _searchBox(),
                  const SizedBox(height: 16),
                  _filterBar(),
                  Padding(
                    padding: const EdgeInsets.only(top: 20, bottom: 4),
                    child: const Text(
                      'All ToDos',
                      style:
                          TextStyle(fontSize: 30, fontWeight: FontWeight.w500),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      '$doneCount of ${_todos.length} done',
                      style: const TextStyle(color: tdGrey),
                    ),
                  ),
                  Expanded(child: _buildList(visible)),
                ],
              ),
            ),
          ),
          _addBar(),
        ],
      ),
    );
  }

  Widget _buildList(List<ToDo> visible) {
    if (!_loaded) {
      return const Center(child: CircularProgressIndicator());
    }
    if (visible.isEmpty) {
      final msg = _todos.isEmpty
          ? 'Nothing to do yet. Add your first ToDo below.'
          : 'No ToDos match your search or filter.';
      return Center(
        child: Text(msg, style: const TextStyle(color: tdGrey)),
      );
    }
    return ListView.builder(
      itemCount: visible.length,
      itemBuilder: (_, i) => ToDoItem(
        key: ValueKey(visible[i].id),
        todo: visible[i],
        onToDoChanged: _toggle,
        onEditItem: _edit,
        onDeleteItem: _delete,
      ),
    );
  }

  Widget _filterBar() {
    const labels = {
      TodoFilter.all: 'All',
      TodoFilter.active: 'Active',
      TodoFilter.done: 'Done',
    };
    return Wrap(
      spacing: 8,
      children: [
        for (final f in TodoFilter.values)
          ChoiceChip(
            key: Key('filter_${f.name}'),
            label: Text(labels[f]!),
            selected: _filter == f,
            onSelected: (_) => setState(() => _filter = f),
          ),
      ],
    );
  }

  Widget _addBar() {
    return Material(
      color: tdBGColor,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: const [
                          BoxShadow(color: Colors.grey, blurRadius: 10.0)
                        ],
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: TextField(
                        key: const Key('add_field'),
                        controller: _addToDoController,
                        onSubmitted: _add,
                        textInputAction: TextInputAction.done,
                        decoration: const InputDecoration(
                            hintText: 'Add a New ToDo Item',
                            border: InputBorder.none),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    key: const Key('add_button'),
                    onPressed: () => _add(_addToDoController.text),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: tdBlue,
                        minimumSize: const Size(60, 60),
                        elevation: 10),
                    child: const Text('+', style: TextStyle(fontSize: 40)),
                  ),
                ],
              ),
              Row(
                children: [
                  DropdownButton<String>(
                    key: const Key('category_dropdown'),
                    value: _newCategory,
                    items: [
                      for (final c in todoCategories)
                        DropdownMenuItem(value: c, child: Text(c)),
                    ],
                    onChanged: (v) =>
                        setState(() => _newCategory = v ?? _newCategory),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: _pickNewDue,
                    icon: const Icon(Icons.event, size: 18),
                    label: Text(
                        _newDue == null ? 'Due date' : formatDate(_newDue!)),
                  ),
                  if (_newDue != null)
                    IconButton(
                      tooltip: 'Clear due date',
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () => setState(() => _newDue = null),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: tdBGColor,
      elevation: 0,
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          PopupMenuButton<String>(
            key: const Key('menu_button'),
            icon: const Icon(Icons.menu, color: tdBlack, size: 30),
            onSelected: (_) => _clearCompleted(),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'clear', child: Text('Clear completed')),
            ],
          ),
          SizedBox(
            height: 40,
            width: 40,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset('assets/images/postsbanner.png'),
            ),
          )
        ],
      ),
    );
  }

  Widget _searchBox() {
    return Container(
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: TextField(
        key: const Key('search_field'),
        onChanged: (value) => setState(() => _query = value),
        decoration: const InputDecoration(
            contentPadding: EdgeInsets.all(0),
            prefixIcon: Icon(Icons.search, color: tdBlack, size: 20),
            prefixIconConstraints: BoxConstraints(maxHeight: 20, minWidth: 25),
            border: InputBorder.none,
            hintText: 'Search'),
      ),
    );
  }
}
