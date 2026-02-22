import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/task_model.dart';

class TaskService {
  final SupabaseClient _db = Supabase.instance.client;

  String get _uid {
    final uid = _db.auth.currentUser?.id;
    if (uid == null) throw Exception('Not logged in');
    return uid;
  }

  Stream<List<TaskModel>> watchMyTasks() {
    return _db
        .from('tasks')
        .stream(primaryKey: ['id'])
        .eq('user_id', _uid)
        .order('created_at', ascending: false)
        .map((rows) => rows.map((e) => TaskModel.fromMap(e)).toList());
  }

  Future<void> addTask({
    required String title,
    String? description,
    int priority = 2,
    DateTime? dueDate,
    String status = 'todo',
    String? category,
  }) async {
    await _db.from('tasks').insert({
      'user_id': _uid,
      'title': title,
      'description': description,
      'priority': priority,
      'due_date': dueDate == null
          ? null
          : '${dueDate.year.toString().padLeft(4, '0')}-'
                '${dueDate.month.toString().padLeft(2, '0')}-'
                '${dueDate.day.toString().padLeft(2, '0')}',
      'status': status,
      'category': category,
      'is_done': status == 'done',
    });
  }

  Future<void> updateTask(
    String taskId, {
    String? title,
    String? description,
    int? priority,
    DateTime? dueDate,
    String? status,
    String? category,
    bool? isDone,
  }) async {
    final payload = <String, dynamic>{};

    if (title != null) payload['title'] = title;
    if (description != null) payload['description'] = description;
    if (priority != null) payload['priority'] = priority;
    if (category != null) payload['category'] = category;

    if (dueDate != null) {
      payload['due_date'] =
          '${dueDate.year.toString().padLeft(4, '0')}-'
          '${dueDate.month.toString().padLeft(2, '0')}-'
          '${dueDate.day.toString().padLeft(2, '0')}';
    }

    if (status != null) {
      payload['status'] = status;
      payload['is_done'] = (status == 'done');
    }

    if (isDone != null) payload['is_done'] = isDone;

    if (payload.isEmpty) return;

    await _db.from('tasks').update(payload).eq('id', taskId);
  }

  Future<void> toggleDone(String taskId, bool nextValue) async {
    await _db
        .from('tasks')
        .update({'is_done': nextValue, 'status': nextValue ? 'done' : 'todo'})
        .eq('id', taskId);
  }

  Future<void> deleteTask(String taskId) async {
    await _db.from('tasks').delete().eq('id', taskId);
  }
}
