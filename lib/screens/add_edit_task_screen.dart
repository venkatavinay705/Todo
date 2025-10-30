import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/task_model.dart';
import '../providers/auth_provider.dart';
import '../providers/task_provider.dart';
import '../services/notification_service.dart';

class AddEditTaskScreen extends StatefulWidget {
  final TaskModel? task;
  const AddEditTaskScreen({super.key, this.task});

  @override
  State<AddEditTaskScreen> createState() => _AddEditTaskScreenState();
}

class _AddEditTaskScreenState extends State<AddEditTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController titleCtrl = TextEditingController();
  final TextEditingController descCtrl = TextEditingController();

  String? category;
  String? priority;
  DateTime? dueDate;
  DateTime? reminderAt;
  bool reminder = false;
  bool loading = false;

  final List<String> defaultCategories = ['Work', 'Personal', 'Shopping', 'Other'];
  final List<String> priorities = ['Low', 'Medium', 'High'];

  @override
  void initState() {
    super.initState();
    if (widget.task != null) {
      final t = widget.task!;
      titleCtrl.text = t.title;
      descCtrl.text = t.description;
      category = t.category;
      priority = t.priority;
      dueDate = t.dueDate?.toDate();
      reminder = t.reminderAt != null;
      reminderAt = t.reminderAt?.toDate();
    }
  }

  @override
  void dispose() {
    titleCtrl.dispose();
    descCtrl.dispose();
    super.dispose();
  }

  Future<void> _save(BuildContext ctx) async {
    if (!_formKey.currentState!.validate() || dueDate == null) {
      ScaffoldMessenger.of(ctx).showSnackBar(
        const SnackBar(content: Text('Please fill all fields and pick a due date.')),
      );
      return;
    }

    setState(() => loading = true);
    try {
      final auth = Provider.of<AuthProvider>(ctx, listen: false);
      final taskProvider = Provider.of<TaskProvider>(ctx, listen: false);
      final now = Timestamp.now();

      // ✅ Ensure valid Timestamp conversion
      final Timestamp due = Timestamp.fromDate(dueDate!);
      final Timestamp? reminderTs =
          (reminder && reminderAt != null) ? Timestamp.fromDate(reminderAt!) : null;

      final newTask = TaskModel(
        id: widget.task?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        title: titleCtrl.text.trim(),
        description: descCtrl.text.trim(),
        category: category ?? defaultCategories.first,
        priority: priority ?? 'Low',
        dueDate: due,
        reminderAt: reminderTs,
        isCompleted: widget.task?.isCompleted ?? false,
        userId: auth.user!.uid,
        createdAt: widget.task?.createdAt ?? now,
        updatedAt: now,
      );

      debugPrint('📝 ADDING TASK DATA: ${newTask.toMap()}');

      if (widget.task == null) {
        await taskProvider.addTask(newTask);
      } else {
        await taskProvider.updateTask(newTask);
      }

      // Schedule notification if reminder is enabled
      if (reminder && reminderAt != null) {
        await NotificationService().scheduleNotification(
          newTask.id.hashCode,
          'Task Reminder: ${newTask.title}',
          'Due ${DateFormat('MMM d, h:mm a').format(dueDate!)}',
          reminderAt!,
        );
      }

      if (!mounted) return;
      Navigator.of(ctx).pop();
    } catch (e) {
      debugPrint('❌ Firestore Save Error: $e');
      ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text('Failed: $e')));
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> _pickDate({required bool isReminder}) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: DateTime(2100),
    );
    if (picked == null) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now),
    );
    if (pickedTime == null) return;

    final fullDate = DateTime(
      picked.year,
      picked.month,
      picked.day,
      pickedTime.hour,
      pickedTime.minute,
    );

    setState(() {
      if (isReminder) {
        reminderAt = fullDate;
      } else {
        dueDate = fullDate;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.task != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Task' : 'Add Task'),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    TextFormField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(labelText: 'Title'),
                      validator: (v) => v!.isEmpty ? 'Enter task title' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: descCtrl,
                      decoration: const InputDecoration(labelText: 'Description'),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: category,
                      items: defaultCategories
                          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                          .toList(),
                      decoration: const InputDecoration(labelText: 'Category'),
                      onChanged: (v) => setState(() => category = v),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: priority,
                      items: priorities
                          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                          .toList(),
                      decoration: const InputDecoration(labelText: 'Priority'),
                      onChanged: (v) => setState(() => priority = v),
                    ),
                    const SizedBox(height: 12),
                    ListTile(
                      title: Text(dueDate == null
                          ? 'Pick Due Date'
                          : 'Due: ${DateFormat('MMM d, h:mm a').format(dueDate!)}'),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: () => _pickDate(isReminder: false),
                    ),
                    SwitchListTile(
                      value: reminder,
                      title: const Text('Set Reminder'),
                      onChanged: (v) => setState(() => reminder = v),
                    ),
                    if (reminder)
                      ListTile(
                        title: Text(reminderAt == null
                            ? 'Pick Reminder Time'
                            : 'Reminder: ${DateFormat('MMM d, h:mm a').format(reminderAt!)}'),
                        trailing: const Icon(Icons.alarm),
                        onTap: () => _pickDate(isReminder: true),
                      ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.save),
                      label: Text(isEditing ? 'Update Task' : 'Add Task'),
                      onPressed: () => _save(context),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
