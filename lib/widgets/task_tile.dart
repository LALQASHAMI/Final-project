import 'package:flutter/material.dart';
import '../models/task_model.dart';

class TaskTile extends StatelessWidget {
  final TaskModel task;
  final VoidCallback onOpen;
  final ValueChanged<bool> onToggle;
  final VoidCallback onDelete;

  const TaskTile({
    super.key,
    required this.task,
    required this.onOpen,
    required this.onToggle,
    required this.onDelete,
  });

  String _dateText(DateTime? d) {
    if (d == null) return 'No due date';
    return '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }

  String _priorityText(int p) {
    switch (p) {
      case 1:
        return 'Low';
      case 3:
        return 'High';
      default:
        return 'Medium';
    }
  }

  Color _priorityColor(int p) {
    switch (p) {
      case 1:
        return Colors.green;
      case 3:
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  Color _statusColor(String s) {
    switch (s) {
      case 'doing':
        return Colors.blue;
      case 'done':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  String _statusText(String s) {
    switch (s) {
      case 'doing':
        return 'Doing';
      case 'done':
        return 'Done';
      default:
        return 'Todo';
    }
  }

  @override
  Widget build(BuildContext context) {
    final due = _dateText(task.dueDate);
    final prText = _priorityText(task.priority);
    final prColor = _priorityColor(task.priority);

    final stText = _statusText(task.status);
    final stColor = _statusColor(task.status);

    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ✅ Checkbox شغال
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Checkbox(
                  value: task.isDone,
                  onChanged: (v) => onToggle(v ?? false),
                ),
              ),
              const SizedBox(width: 10),

              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        decoration: task.isDone
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    if ((task.description ?? '').trim().isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        task.description!.trim(),
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          height: 1.25,
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        Chip(
                          label: Text(prText),
                          backgroundColor: prColor.withOpacity(.12),
                          labelStyle: TextStyle(
                            color: prColor,
                            fontWeight: FontWeight.w700,
                          ),
                          side: BorderSide(color: prColor.withOpacity(.25)),
                        ),
                        Chip(
                          label: Text('Due: $due'),
                          backgroundColor: Colors.grey.shade100,
                          side: BorderSide(
                            color: Colors.grey.shade200,
                            width: 1,
                          ),
                        ),
                        Chip(
                          label: Text(stText),
                          backgroundColor: stColor.withOpacity(.12),
                          labelStyle: TextStyle(
                            color: stColor,
                            fontWeight: FontWeight.w700,
                          ),
                          side: BorderSide(color: stColor.withOpacity(.25)),
                        ),
                        if ((task.category ?? '').trim().isNotEmpty)
                          Chip(
                            label: Text(task.category!.trim()),
                            backgroundColor: Colors.teal.withOpacity(.10),
                            labelStyle: const TextStyle(
                              color: Colors.teal,
                              fontWeight: FontWeight.w700,
                            ),
                            side: BorderSide(
                              color: Colors.teal.withOpacity(.25),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 10),

              // ✅ Delete شغال (IconButton مستقل عن InkWell)
              IconButton(
                tooltip: 'Delete',
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
