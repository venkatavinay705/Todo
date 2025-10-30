import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});
  static const String _appVersion = '1.0.0';
  static const String _developer = 'Your Name'; // TODO: Change
  static const String _website = 'https://yourwebsite.com'; // TODO: Change
  static const String _email = 'mailto:contact@yourwebsite.com'; // TODO: Change
  static const String _github = 'https://github.com/your/taskmate'; // TODO: Change

  Future<void> _open(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: ListView(
        padding: const EdgeInsets.all(32),
        children: [
          Center(
            child: Image.asset('assets/logo.png', width: 100, height: 100),
          ),
          const SizedBox(height: 18),
          Center(
            child: Column(
              children: const [
                Text('TaskMate', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                Text('v$_appVersion', style: TextStyle(color: Colors.grey)),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Text(
              'TaskMate is your all-in-one smart to-do manager with real-time sync, reminders, and productivity features.',
              textAlign: TextAlign.center),
          const SizedBox(height: 30),
          const Divider(),
          const SizedBox(height: 14),
          ListTile(
            leading: const Icon(Icons.email),
            title: const Text('Contact Developer'),
            subtitle: const Text(_email),
            onTap: () => _open(_email),
          ),
          ListTile(
            leading: const Icon(Icons.web),
            title: const Text('Website'),
            subtitle: const Text(_website),
            onTap: () => _open(_website),
          ),
          ListTile(
            leading: const Icon(Icons.code),
            title: const Text('Source on GitHub'),
            subtitle: const Text(_github),
            onTap: () => _open(_github),
          ),
        ],
      ),
    );
  }
}
