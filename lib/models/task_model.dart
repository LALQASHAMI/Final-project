class TaskModel {
  final String id;
  final String title;
  final String? description;
  final int priority;
  final DateTime? dueDate;
  final bool isDone;
  final String status;
  final String? category;

  TaskModel({
    required this.id,
    required this.title,
    this.description,
    required this.priority,
    this.dueDate,
    required this.isDone,
    required this.status,
    this.category,
  });

  factory TaskModel.fromMap(Map<String, dynamic> map) {
    return TaskModel(
      id: map['id'],
      title: map['title'] ?? '',
      description: map['description'],
      priority: map['priority'] ?? 2,
      dueDate: map['due_date'] != null ? DateTime.parse(map['due_date']) : null,
      isDone: map['is_done'] ?? false,
      status: map['status'] ?? 'todo',
      category: map['category'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'priority': priority,
      'due_date': dueDate?.toIso8601String(),
      'is_done': isDone,
      'status': status,
      'category': category,
    };
  }
}
