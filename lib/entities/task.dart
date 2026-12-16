// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

enum Priority { low, medium, high }

class Task {
  final String id;
  final String title;
  final String description;
  final Priority priority;
  final DateTime dueDate;
  final bool completed;

  Task({
    this.id = '',
    required this.title,
    this.description = '',
    this.priority = Priority.medium,
    required this.dueDate,
    this.completed = false,
  });

  Map<String, dynamic> toJson() => {
    'title': title,
    'description': description,
    'priority': priority.name,
    'dueDate': dueDate.toUtc().toIso8601String(),
    'completed': completed,
  };

  Task copyWith({
    String? id,
    String? title,
    String? description,
    Priority? priority,
    DateTime? dueDate,
    bool? completed,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      dueDate: dueDate ?? this.dueDate,
      completed: completed ?? this.completed,
    );
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['_id'],
      title: json['title'],
      description: json['description'] ?? '',
      priority: Priority.values.byName(json['priority'] ?? 'medium'),
      dueDate: DateTime.parse(json['dueDate']).toLocal(),
      completed: json['completed'] ?? false,
    );
  }

  @override
  String toString() {
    return 'Task(id: $id, title: $title, description: $description, priority: $priority, dueDate: $dueDate, completed: $completed)';
  }

  @override
  bool operator ==(covariant Task other) {
    if (identical(this, other)) return true;

    return other.id == id &&
        other.title == title &&
        other.description == description &&
        other.priority == priority &&
        other.dueDate == dueDate &&
        other.completed == completed;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        title.hashCode ^
        description.hashCode ^
        priority.hashCode ^
        dueDate.hashCode ^
        completed.hashCode;
  }
}
