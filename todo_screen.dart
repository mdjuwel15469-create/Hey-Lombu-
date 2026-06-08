import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/todo_provider.dart';
import '../models/todo_model.dart';
import '../utils/theme.dart';

class TodoScreen extends StatelessWidget {
  const TodoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final todoProvider = context.watch<TodoProvider>();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(gradient: JarvisGradients.bgGrad),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(context, todoProvider),
              // Stats row
              _buildStats(todoProvider),
              // Tab view
              Expanded(
                child: DefaultTabController(
                  length: 2,
                  child: Column(
                    children: [
                      TabBar(
                        indicatorColor: JarvisTheme.neonBlue,
                        labelColor: JarvisTheme.neonCyan,
                        unselectedLabelColor: JarvisTheme.textDim,
                        labelStyle: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1),
                        tabs: [
                          Tab(text: 'PENDING (${todoProvider.pending.length})'),
                          Tab(text: 'DONE (${todoProvider.completed.length})'),
                        ],
                      ),
                      Expanded(
                        child: TabBarView(
                          children: [
                            _TodoList(todos: todoProvider.pending, isPending: true),
                            _TodoList(todos: todoProvider.completed, isPending: false),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addTodo(context),
        backgroundColor: JarvisTheme.neonBlue,
        foregroundColor: Colors.black,
        child: const Icon(Icons.add_task),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, TodoProvider todoProvider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 3, height: 20,
                decoration: BoxDecoration(
                  color: JarvisTheme.neonBlue,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'TASKS',
                style: TextStyle(
                  color: JarvisTheme.neonCyan,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 4,
                ),
              ),
            ],
          ),
          if (todoProvider.completed.isNotEmpty)
            TextButton.icon(
              onPressed: todoProvider.clearCompleted,
              icon: const Icon(Icons.cleaning_services_outlined, size: 16),
              label: const Text('Clear Done'),
              style: TextButton.styleFrom(foregroundColor: JarvisTheme.textDim),
            ),
        ],
      ),
    );
  }

  Widget _buildStats(TodoProvider todoProvider) {
    final total = todoProvider.todos.length;
    final done = todoProvider.completed.length;
    final progress = total == 0 ? 0.0 : done / total;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: JarvisTheme.bgCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: JarvisTheme.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$done / $total tasks completed',
                  style: const TextStyle(color: JarvisTheme.textSecondary, fontSize: 13),
                ),
                Text(
                  '${(progress * 100).toInt()}%',
                  style: const TextStyle(
                    color: JarvisTheme.neonCyan,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: JarvisTheme.bgMid,
                valueColor: const AlwaysStoppedAnimation<Color>(JarvisTheme.neonBlue),
                minHeight: 6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _addTodo(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const _AddTodoSheet(),
    );
  }
}

class _TodoList extends StatelessWidget {
  final List<TodoModel> todos;
  final bool isPending;

  const _TodoList({required this.todos, required this.isPending});

  @override
  Widget build(BuildContext context) {
    if (todos.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isPending ? Icons.task_alt : Icons.check_circle_outline,
              size: 56,
              color: JarvisTheme.textDim.withOpacity(0.4),
            ),
            const SizedBox(height: 16),
            Text(
              isPending ? 'No pending tasks!' : 'Nothing completed yet',
              style: const TextStyle(color: JarvisTheme.textDim, fontSize: 15),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      physics: const BouncingScrollPhysics(),
      itemCount: todos.length,
      itemBuilder: (_, i) => _TodoItem(todo: todos[i]),
    );
  }
}

class _TodoItem extends StatelessWidget {
  final TodoModel todo;
  const _TodoItem({required this.todo});

  Color get _priorityColor {
    switch (todo.priority) {
      case TodoPriority.high: return JarvisTheme.error;
      case TodoPriority.medium: return JarvisTheme.neonGold;
      case TodoPriority.low: return JarvisTheme.success;
    }
  }

  @override
  Widget build(BuildContext context) {
    final todoProvider = context.read<TodoProvider>();

    return Dismissible(
      key: Key(todo.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: JarvisTheme.error.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete_outline, color: JarvisTheme.error),
      ),
      onDismissed: (_) => todoProvider.deleteTodo(todo.id),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: JarvisTheme.bgCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: todo.isDone
                ? JarvisTheme.border
                : _priorityColor.withOpacity(0.3),
          ),
        ),
        child: Row(
          children: [
            GestureDetector(
              onTap: () => todoProvider.toggleTodo(todo.id),
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: todo.isDone
                      ? JarvisTheme.success
                      : Colors.transparent,
                  border: Border.all(
                    color: todo.isDone
                        ? JarvisTheme.success
                        : _priorityColor,
                    width: 2,
                  ),
                ),
                child: todo.isDone
                    ? const Icon(Icons.check, size: 14, color: Colors.black)
                    : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    todo.title,
                    style: TextStyle(
                      color: todo.isDone
                          ? JarvisTheme.textDim
                          : JarvisTheme.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      decoration: todo.isDone
                          ? TextDecoration.lineThrough
                          : null,
                      decorationColor: JarvisTheme.textDim,
                    ),
                  ),
                  if (todo.dueDate != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Due: ${DateFormat('MMM d, hh:mm a').format(todo.dueDate!)}',
                      style: TextStyle(
                        color: todo.dueDate!.isBefore(DateTime.now()) && !todo.isDone
                            ? JarvisTheme.error
                            : JarvisTheme.textDim,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: _priorityColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _priorityColor.withOpacity(0.3)),
              ),
              child: Text(
                todo.priority.name.toUpperCase(),
                style: TextStyle(
                  color: _priorityColor,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddTodoSheet extends StatefulWidget {
  const _AddTodoSheet();

  @override
  State<_AddTodoSheet> createState() => _AddTodoSheetState();
}

class _AddTodoSheetState extends State<_AddTodoSheet> {
  final _titleCtrl = TextEditingController();
  TodoPriority _priority = TodoPriority.medium;
  DateTime? _dueDate;

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (_titleCtrl.text.trim().isEmpty) return;
    context.read<TodoProvider>().addTodo(
      title: _titleCtrl.text.trim(),
      priority: _priority,
      dueDate: _dueDate,
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 20, right: 20, top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      decoration: const BoxDecoration(
        color: JarvisTheme.bgCard,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: JarvisTheme.neonBlue)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'NEW TASK',
            style: TextStyle(
              color: JarvisTheme.neonCyan,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _titleCtrl,
            autofocus: true,
            style: const TextStyle(color: JarvisTheme.textPrimary),
            decoration: const InputDecoration(hintText: 'Task title...'),
          ),
          const SizedBox(height: 16),
          const Text('Priority', style: TextStyle(color: JarvisTheme.textDim, fontSize: 12)),
          const SizedBox(height: 8),
          Row(
            children: TodoPriority.values.map((p) {
              final colors = {
                TodoPriority.low: JarvisTheme.success,
                TodoPriority.medium: JarvisTheme.neonGold,
                TodoPriority.high: JarvisTheme.error,
              };
              final color = colors[p]!;
              final selected = _priority == p;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _priority = p),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: selected ? color.withOpacity(0.2) : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: selected ? color : JarvisTheme.border,
                      ),
                    ),
                    child: Text(
                      p.name.toUpperCase(),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: selected ? color : JarvisTheme.textDim,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _save,
              child: const Text('ADD TASK', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2)),
            ),
          ),
        ],
      ),
    );
  }
}
