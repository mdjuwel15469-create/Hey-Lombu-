import 'package:uuid/uuid.dart';

enum TodoPriority { low, medium, high }

class TodoModel {
  final String id;
  String title;
  bool isDone;
  TodoPriority priority;
  DateTime? dueDate;
  final DateTime createdAt;

  TodoModel({
    String? id,
    required this.title,
    this.isDone = false,
    this.priority = TodoPriority.medium,
    this.dueDate,
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'isDone': isDone ? 1 : 0,
        'priority': priority.index,
        'dueDate': dueDate?.millisecondsSinceEpoch,
        'createdAt': createdAt.millisecondsSinceEpoch,
      };

  factory TodoModel.fromMap(Map<String, dynamic> map) => TodoModel(
        id: map['id'],
        title: map['title'],
        isDone: map['isDone'] == 1,
        priority: TodoPriority.values[map['priority'] ?? 1],
        dueDate: map['dueDate'] != null
            ? DateTime.fromMillisecondsSinceEpoch(map['dueDate'])
            : null,
        createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt']),
      );
}
