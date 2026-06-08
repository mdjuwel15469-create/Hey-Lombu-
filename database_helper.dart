import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/chat_message.dart';
import '../models/note_model.dart';
import '../models/todo_model.dart';
import 'constants.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, AppConstants.dbName);
    return await openDatabase(
      path,
      version: AppConstants.dbVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Chat messages
    await db.execute('''
      CREATE TABLE ${AppConstants.chatTable} (
        id TEXT PRIMARY KEY,
        role TEXT NOT NULL,
        content TEXT NOT NULL,
        timestamp INTEGER NOT NULL,
        isVoice INTEGER DEFAULT 0
      )
    ''');

    // Notes
    await db.execute('''
      CREATE TABLE ${AppConstants.notesTable} (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        createdAt INTEGER NOT NULL,
        updatedAt INTEGER NOT NULL,
        color INTEGER DEFAULT 0
      )
    ''');

    // Todos
    await db.execute('''
      CREATE TABLE ${AppConstants.todosTable} (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        isDone INTEGER DEFAULT 0,
        priority INTEGER DEFAULT 1,
        dueDate INTEGER,
        createdAt INTEGER NOT NULL
      )
    ''');

    // Reminders
    await db.execute('''
      CREATE TABLE ${AppConstants.remindersTable} (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        body TEXT,
        scheduledAt INTEGER NOT NULL,
        isActive INTEGER DEFAULT 1
      )
    ''');
  }

  // ---- CHAT ----
  Future<void> insertChat(ChatMessage msg) async {
    final db = await database;
    await db.insert(AppConstants.chatTable, msg.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<ChatMessage>> getChats({int limit = 100}) async {
    final db = await database;
    final maps = await db.query(
      AppConstants.chatTable,
      orderBy: 'timestamp DESC',
      limit: limit,
    );
    return maps.map((m) => ChatMessage.fromMap(m)).toList().reversed.toList();
  }

  Future<void> clearChats() async {
    final db = await database;
    await db.delete(AppConstants.chatTable);
  }

  // ---- NOTES ----
  Future<void> insertNote(NoteModel note) async {
    final db = await database;
    await db.insert(AppConstants.notesTable, note.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<NoteModel>> getNotes() async {
    final db = await database;
    final maps = await db.query(
      AppConstants.notesTable,
      orderBy: 'updatedAt DESC',
    );
    return maps.map((m) => NoteModel.fromMap(m)).toList();
  }

  Future<void> updateNote(NoteModel note) async {
    final db = await database;
    await db.update(
      AppConstants.notesTable,
      note.toMap(),
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  Future<void> deleteNote(String id) async {
    final db = await database;
    await db.delete(AppConstants.notesTable, where: 'id = ?', whereArgs: [id]);
  }

  // ---- TODOS ----
  Future<void> insertTodo(TodoModel todo) async {
    final db = await database;
    await db.insert(AppConstants.todosTable, todo.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<TodoModel>> getTodos() async {
    final db = await database;
    final maps = await db.query(
      AppConstants.todosTable,
      orderBy: 'createdAt DESC',
    );
    return maps.map((m) => TodoModel.fromMap(m)).toList();
  }

  Future<void> updateTodo(TodoModel todo) async {
    final db = await database;
    await db.update(AppConstants.todosTable, todo.toMap(),
        where: 'id = ?', whereArgs: [todo.id]);
  }

  Future<void> deleteTodo(String id) async {
    final db = await database;
    await db.delete(AppConstants.todosTable, where: 'id = ?', whereArgs: [id]);
  }
}
