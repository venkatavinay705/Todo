import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/task_provider.dart';
import '../providers/category_provider.dart';
import '../widgets/task_card.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/appbar.dart';
import '../widgets/shimmer_loader.dart';
import 'add_edit_task_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';
import 'about_screen.dart';
import '../utils/date_utils.dart';
import 'login_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:todo/models/task_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tabIndex = 0;
  late AuthProvider auth;
  late TaskProvider taskProvider;
  late CategoryProvider categoryProvider;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    auth = Provider.of<AuthProvider>(context);
    taskProvider = Provider.of<TaskProvider>(context);
    categoryProvider = Provider.of<CategoryProvider>(context);
    if (auth.user != null) {
      // 🔄 Real-time listener setup
      taskProvider.listenToTasks(auth.user!.uid);
      categoryProvider.listenToCategories(auth.user!.uid);
    }
  }

  Future<void> _refresh() async {
    // Firestore listeners auto-refresh; this is for pull-to-refresh animation only
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final tabs = ['All Tasks', 'Today', 'Upcoming', 'Completed'];

    // 🔎 Filter tasks dynamically
    List<TaskModel> _getTasksForTab() {
      final all = taskProvider.tasks;
      if (_tabIndex == 1) {
        return all
            .where((t) => AppDateUtils.isToday(t.dueDate.toDate()) && !t.isCompleted)
            .toList();
      } else if (_tabIndex == 2) {
        return all
            .where((t) => AppDateUtils.isUpcoming(t.dueDate.toDate()) && !t.isCompleted)
            .toList();
      } else if (_tabIndex == 3) {
        return all.where((t) => t.isCompleted).toList();
      }
      return all;
    }

    return Scaffold(
      appBar: MyAppBar(
        username: auth.user?.displayName ?? 'User',
        photoURL: auth.user?.photoURL,
        onProfile: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ProfileScreen()),
        ),
        onSettings: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const SettingsScreen()),
        ),
        onAbout: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AboutScreen()),
        ),
        actions: [ // ✅ Fixed here
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () async {
              await fb_auth.FirebaseAuth.instance.signOut();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (_) => false,
                );
              }
            },
          ),
        ],
      ),

      // 🔄 Main body
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: taskProvider.isLoading
            ? const ShimmerLoader()
            : _getTasksForTab().isEmpty
                ? Center(
                    child: Text(
                      'No tasks in ${tabs[_tabIndex]}',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(top: 10, bottom: 100),
                    itemCount: _getTasksForTab().length,
                    itemBuilder: (_, i) {
                      final task = _getTasksForTab()[i];
                      return TaskCard(
                        task: task,
                        onCompleted: task.isCompleted
                            ? null
                            : () async {
                                final res = await showDialog<bool>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text('Mark Completed'),
                                    content: const Text(
                                        'Do you want to mark this task as completed?'),
                                    actions: [
                                      TextButton(
                                          onPressed: () => Navigator.pop(ctx, false),
                                          child: const Text('No')),
                                      ElevatedButton(
                                          onPressed: () => Navigator.pop(ctx, true),
                                          child: const Text('Yes')),
                                    ],
                                  ),
                                );
                                if (res == true) {
                                  await taskProvider.updateTask(
                                    TaskModel(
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
                                      updatedAt: Timestamp.now(), // ✅ instant update
                                    ),
                                  );
                                }
                              },
                        onDelete: () async {
                          await taskProvider.deleteTask(task.id);
                        },
                        onTap: null,
                      );
                    },
                  ),
      ),

      // 🧭 Bottom navigation
      bottomNavigationBar: MyBottomNav(
        currentIndex: _tabIndex,
        onTap: (i) => setState(() => _tabIndex = i),
      ),

      // ➕ Floating Action Button to add a new task
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AddEditTaskScreen()),
        ),
        tooltip: 'Add Task',
        child: const Icon(Icons.add),
      ),
    );
  }
}
