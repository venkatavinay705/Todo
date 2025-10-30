import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/task_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final taskProvider = Provider.of<TaskProvider>(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Dark Mode'),
            value: themeProvider.isDarkMode,
            onChanged: (_) => themeProvider.toggleTheme(),
            secondary: const Icon(Icons.brightness_6),
          ),
          SwitchListTile(
            title: const Text('Push Notifications'),
            value: true, // TODO: Implement toggleable notifications state
            onChanged: (v) {
              // Here you'd set notification preference in app state/settings
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Notification toggle not fully implemented.')), // Info only
              );
            },
            secondary: const Icon(Icons.notifications),
          ),
          ListTile(
            leading: const Icon(Icons.cleaning_services),
            title: const Text('Clear all completed tasks'),
            onTap: () async {
              final toDelete = taskProvider.tasks.where((t) => t.isCompleted).toList();
              for (final t in toDelete) {
                await taskProvider.deleteTask(t.id);
              }
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('All completed tasks cleared.')),
              );
            },
          )
        ],
      ),
    );
  }
}
