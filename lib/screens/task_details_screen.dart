import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task_model.dart';
import '../providers/task_provider.dart';
import '../utils/date_utils.dart';
import 'add_edit_task_screen.dart';
import 'package:share/share.dart';

class TaskDetailsScreen extends StatelessWidget {
  final TaskModel task;
  const TaskDetailsScreen({super.key, required this.task});

  void _shareTask(BuildContext ctx) {
    final text = 'Task: ${task.title}\n\nDescription: ${task.description}\n\nDue: ${AppDateUtils.formatDateTime(task.dueDate.toDate())}\nCategory: ${task.category}, Priority: ${task.priority}';
    Share.share(text, subject: 'TaskMate: ${task.title}');
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = Provider.of<TaskProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Details'),
        actions: [
          IconButton(icon: const Icon(Icons.share), onPressed: () => _shareTask(context)),
          IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) => AddEditTaskScreen(task: task)),
                );
              }),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              await taskProvider.deleteTask(task.id);
              if (context.mounted) Navigator.of(context).pop();
            },
          ),
        ],
      ),
      body: Hero(
        tag: 'task_${task.id}',
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(task.title, style: Theme.of(context).textTheme.headlineSmall),
                  Checkbox(
                    value: task.isCompleted,
                    onChanged: (val) async {
                      final updated = TaskModel(
                        id: task.id,
                        title: task.title,
                        description: task.description,
                        category: task.category,
                        priority: task.priority,
                        dueDate: task.dueDate,
                        reminderAt: task.reminderAt,
                        isCompleted: true,
                        userId: task.userId,
                        createdAt: task.createdAt,
                        updatedAt: task.updatedAt,
                      );
                      await taskProvider.updateTask(updated);
                      if (context.mounted) Navigator.of(context).pop();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (task.description.isNotEmpty)
                Text(task.description, style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: 18),
              Row(children: [
                Icon(Icons.calendar_today, size: 18),
                const SizedBox(width: 6),
                Text(AppDateUtils.formatDateTime(task.dueDate.toDate())),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                Icon(Icons.category, size: 18),
                const SizedBox(width: 6),
                Text(task.category),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                Icon(Icons.priority_high, size: 18),
                const SizedBox(width: 6),
                Text(task.priority),
              ]),
              if (task.reminderAt != null) ...[
                const SizedBox(height: 14),
                Row(
                  children: [
                    Icon(Icons.alarm, size: 18),
                    const SizedBox(width: 6),
                    Text('Remind: ${AppDateUtils.formatDateTime(task.reminderAt!.toDate())}'),
                  ],
                ),
              ],
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Created: ${AppDateUtils.formatDateTime(task.createdAt.toDate())}', style: Theme.of(context).textTheme.bodySmall),
                  Text('Updated: ${AppDateUtils.formatDateTime(task.updatedAt.toDate())}', style: Theme.of(context).textTheme.bodySmall),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
