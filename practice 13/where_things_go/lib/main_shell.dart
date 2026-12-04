import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'features/auth/auth_model.dart';
import 'features/profile/profile_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/users/new_user_screen.dart';
import 'features/users/users_screen.dart';
import 'features/users/widgets/users_header.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = const [
      UsersScreen(),
      ProfileScreen(),
      SettingsScreen(),
    ];
    return Scaffold(
      appBar: UsersHeader(
        title: ['Users', 'Profile', 'Settings'][_index],
        actions: [
          if (_index == 0)
            IconButton(
              tooltip: 'Add user',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const NewUserScreen(),
                ),
              ),
              icon: const Icon(Icons.person_add_alt_1),
            ),
          IconButton(
            tooltip: 'Sign out',
            onPressed: () => context.read<AuthModel>().logout(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.people), label: 'Users'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}
