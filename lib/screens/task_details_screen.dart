import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../services/task_service.dart';

class TaskDetailsScreen extends StatefulWidget {
  final TaskModel task;

  const TaskDetailsScreen({super.key, required this.task});

  @override
  State<TaskDetailsScreen> createState() => _TaskDetailsScreenState();
}

class _TaskDetailsScreenState extends State<TaskDetailsScreen> {
  final TaskService _service = TaskService();

  late final TextEditingController _title;
  late final TextEditingController _desc;
  late final TextEditingController _category;

  late int _priority;
  DateTime? _dueDate;
  late String _status;
  late bool _done;

  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.task.title);
    _desc = TextEditingController(text: widget.task.description ?? '');
    _category = TextEditingController(text: widget.task.category ?? '');

    _priority = widget.task.priority;
    _dueDate = widget.task.dueDate;
    _status = widget.task.status;
    _done = widget.task.isDone;
  }

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    _category.dispose();
    super.dispose();
  }

  String _dateText(DateTime? d) {
    if (d == null) return 'No due date';
    return '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 5),
      initialDate: _dueDate ?? now,
    );
    if (picked == null) return;
    setState(() => _dueDate = picked);
  }

  Future<void> _save() async {
    if (_title.text.trim().isEmpty) {
      _snack('Title is required');
      return;
    }

    setState(() => _loading = true);

    try {
      // ✅ هذا هو التصحيح: taskId أول باراميتر (positional)
      await _service.updateTask(
        widget.task.id,
        title: _title.text.trim(),
        description: _desc.text.trim().isEmpty ? null : _desc.text.trim(),
        priority: _priority,
        dueDate: _dueDate,
        status: _status,
        category: _category.text.trim().isEmpty ? null : _category.text.trim(),
        isDone: _done,
      );

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      _snack('Failed: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Delete task?'),
            content: const Text('This cannot be undone.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Delete'),
              ),
            ],
          ),
        ) ??
        false;

    if (!ok) return;

    setState(() => _loading = true);
    try {
      await _service.deleteTask(widget.task.id);
      if (!mounted) return;
      Navigator.pop(context);
      _snack('Deleted');
    } catch (e) {
      _snack('Failed: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        title: const Text('Task Details'),
        actions: [
          IconButton(
            tooltip: 'Delete',
            onPressed: _loading ? null : _delete,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _title,
            decoration: const InputDecoration(
              labelText: 'Title',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _desc,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Description (optional)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            value: _priority,
            decoration: const InputDecoration(
              labelText: 'Priority',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(value: 1, child: Text('Low')),
              DropdownMenuItem(value: 2, child: Text('Medium')),
              DropdownMenuItem(value: 3, child: Text('High')),
            ],
            onChanged:
                _loading ? null : (v) => setState(() => _priority = v ?? 2),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _status,
            decoration: const InputDecoration(
              labelText: 'Status',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(value: 'todo', child: Text('Todo')),
              DropdownMenuItem(value: 'doing', child: Text('Doing')),
              DropdownMenuItem(value: 'done', child: Text('Done')),
            ],
            onChanged: _loading
                ? null
                : (v) {
                    final next = v ?? 'todo';
                    setState(() {
                      _status = next;
                      _done = (next == 'done');
                    });
                  },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _category,
            decoration: const InputDecoration(
              labelText: 'Category (optional)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _loading ? null : _pickDate,
            icon: const Icon(Icons.calendar_month),
            label: Text('Due: ${_dateText(_dueDate)}'),
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            value: _done,
            onChanged: _loading
                ? null
                : (v) => setState(() {
                      _done = v;
                      _status = v ? 'done' : 'todo';
                    }),
            title: const Text('Mark as done'),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: _loading ? null : _save,
              icon: _loading
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: Text(_loading ? 'Saving...' : 'Save'),
            ),
          ),
        ],
      ),
    );
  }
}
