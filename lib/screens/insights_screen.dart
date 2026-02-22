import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../services/task_service.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final svc = TaskService();
    final scheme = Theme.of(context).colorScheme;

    Widget statCard(String title, String value, IconData icon) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: scheme.primary.withOpacity(.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: scheme.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: scheme.onSurface.withOpacity(.7),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      value,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    int countDueToday(List<TaskModel> tasks) {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      return tasks.where((t) {
        if (t.dueDate == null) return false;
        final d = DateTime(t.dueDate!.year, t.dueDate!.month, t.dueDate!.day);
        return d == today && !t.isDone;
      }).length;
    }

    int countOverdue(List<TaskModel> tasks) {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      return tasks.where((t) {
        if (t.dueDate == null) return false;
        final d = DateTime(t.dueDate!.year, t.dueDate!.month, t.dueDate!.day);
        return d.isBefore(today) && !t.isDone;
      }).length;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Insights',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: StreamBuilder<List<TaskModel>>(
            stream: svc.watchMyTasks(),
            builder: (context, snap) {
              final tasks = snap.data ?? [];
              final total = tasks.length;
              final done = tasks.where((t) => t.isDone).length;
              final active = total - done;
              final dueToday = countDueToday(tasks);
              final overdue = countOverdue(tasks);
              final high = tasks
                  .where((t) => t.priority == 3 && !t.isDone)
                  .length;

              return ListView(
                children: [
                  statCard('Total Tasks', '$total', Icons.list_alt_rounded),
                  const SizedBox(height: 12),
                  statCard(
                    'Active Tasks',
                    '$active',
                    Icons.playlist_add_check_circle_rounded,
                  ),
                  const SizedBox(height: 12),
                  statCard('Completed', '$done', Icons.task_alt_rounded),
                  const SizedBox(height: 12),
                  statCard('Due Today', '$dueToday', Icons.today_rounded),
                  const SizedBox(height: 12),
                  statCard('Overdue', '$overdue', Icons.warning_amber_rounded),
                  const SizedBox(height: 12),
                  statCard(
                    'High Priority (Active)',
                    '$high',
                    Icons.priority_high_rounded,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
