import 'package:flutter/material.dart';

class MyAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String username;
  final String? photoURL;
  final VoidCallback? onProfile;
  final VoidCallback? onSettings;
  final VoidCallback? onAbout;
  final VoidCallback? onLogout;
  final List<Widget>? actions;

  const MyAppBar({
    super.key,
    required this.username,
    this.photoURL,
    this.onProfile,
    this.onSettings,
    this.onAbout,
    this.onLogout,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Row(
        children: [
          GestureDetector(
            onTap: onProfile,
            child: CircleAvatar(
              radius: 18,
              backgroundImage: (photoURL != null && photoURL!.isNotEmpty)
                  ? NetworkImage(photoURL!)
                  : null,
              child: (photoURL == null || photoURL!.isEmpty)
                  ? const Icon(Icons.person)
                  : null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Hi, $username! 👋',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
      actions: [
        if (actions != null) ...actions!,
        IconButton(
          tooltip: 'Settings',
          onPressed: onSettings,
          icon: const Icon(Icons.settings),
        ),
        IconButton(
          tooltip: 'About',
          onPressed: onAbout,
          icon: const Icon(Icons.info_outline),
        ),
        IconButton(
          tooltip: 'Logout',
          onPressed: onLogout,
          icon: const Icon(Icons.logout),
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
