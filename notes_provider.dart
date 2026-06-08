import 'package:flutter/material.dart';
import '../models/note_model.dart';
import '../models/todo_model.dart';
import '../utils/database_helper.dart';

class NotesProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper();
  List<NoteModel> _notes = [];

  List<NoteModel> get notes => _notes;

  Future<void> loadNotes() async {
    _notes = await _db.getNotes();
    notifyListeners();
  }

  Future<void> addNote({required String title, required String content, int color = 0}) async {
    final note = NoteModel(title: title, content: content, color: color);
    await _db.insertNote(note);
    _notes.insert(0, note);
    notifyListeners();
  }

  Future<void> updateNote(NoteModel note) async {
    note.updatedAt = DateTime.now();
    await _db.updateNote(note);
    final idx = _notes.indexWhere((n) => n.id == note.id);
    if (idx != -1) {
      _notes[idx] = note;
      notifyListeners();
    }
  }

  Future<void> deleteNote(String id) async {
    await _db.deleteNote(id);
    _notes.removeWhere((n) => n.id == id);
    notifyListeners();
  }
}

class TodoProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper();
  List<TodoModel> _todos = [];

  List<TodoModel> get todos => _todos;
  List<TodoModel> get pending => _todos.where((t) => !t.isDone).toList();
  List<TodoModel> get completed => _todos.where((t) => t.isDone).toList();

  Future<void> loadTodos() async {
    _todos = await _db.getTodos();
    notifyListeners();
  }

  Future<void> addTodo({
    required String title,
    TodoPriority priority = TodoPriority.medium,
    DateTime? dueDate,
  }) async {
    final todo = TodoModel(title: title, priority: priority, dueDate: dueDate);
    await _db.insertTodo(todo);
    _todos.insert(0, todo);
    notifyListeners();
  }

  Future<void> toggleTodo(String id) async {
    final idx = _todos.indexWhere((t) => t.id == id);
    if (idx != -1) {
      _todos[idx].isDone = !_todos[idx].isDone;
      await _db.updateTodo(_todos[idx]);
      notifyListeners();
    }
  }

  Future<void> deleteTodo(String id) async {
    await _db.deleteTodo(id);
    _todos.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  Future<void> clearCompleted() async {
    for (final t in completed) {
      await _db.deleteTodo(t.id);
    }
    _todos.removeWhere((t) => t.isDone);
    notifyListeners();
  }
}
