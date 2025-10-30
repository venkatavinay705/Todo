import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../utils/date_utils.dart';

class TaskCard extends StatelessWidget {
  final TaskModel task;
  final VoidCallback? onTap;
  final VoidCallback? onCompleted;
  final VoidCallback? onDelete;
  const TaskCard({super.key, required this.task, this.onTap, this.onCompleted, this.onDelete});

  Color getPriorityColor(String priority, BuildContext context) {
    switch (priority) {
      case 'High':
        return Colors.redAccent;
      case 'Medium':
        return Colors.orangeAccent;
      default:
        return Theme.of(context).colorScheme.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(task.id),
      background: Container(
        color: Colors.green,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 24),
        child: const Icon(Icons.check, color: Colors.white, size: 28),
      ),
      secondaryBackground: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: const Icon(Icons.delete, color: Colors.white, size: 28),
      ),
      onDismissed: (dir) {
        if (dir == DismissDirection.startToEnd && onCompleted != null) {
          onCompleted!();
        } else if (dir == DismissDirection.endToStart && onDelete != null) {
          onDelete!();
        }
      },
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Hero(
          tag: 'task_${task.id}',
          child: Card(
            elevation: 2,
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(18.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Checkbox(
                    value: task.isCompleted,
                    shape: const CircleBorder(),
                    onChanged: (_) => onCompleted?.call(),
                    activeColor: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.title,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              decoration: task.isCompleted ? TextDecoration.lineThrough : null),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (task.description.isNotEmpty)
                          Text(
                            task.description,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 7,
                          children: [
                            _DateChip(date: task.dueDate.toDate()),
                            _PriorityChip(priority: task.priority, color: getPriorityColor(task.priority, context)),
                            _CategoryChip(category: task.category),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DateChip extends StatelessWidget {
  final DateTime date;
  const _DateChip({required this.date});
  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(AppDateUtils.formatDateTime(date), style: const TextStyle(fontSize: 12)),
      avatar: const Icon(Icons.calendar_today, size: 15),
    );
  }
}

class _PriorityChip extends StatelessWidget {
  final String priority;
  final Color color;
  const _PriorityChip({required this.priority, required this.color});
  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(priority, style: const TextStyle(fontSize: 12, color: Colors.white)),
      backgroundColor: color,
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String category;
  const _CategoryChip({required this.category});
  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(category, style: const TextStyle(fontSize: 12)),
      avatar: const Icon(Icons.label, size: 14),
    );
  }
}
