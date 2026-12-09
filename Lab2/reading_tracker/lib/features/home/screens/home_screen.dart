import 'package:material_ui/material_ui.dart';

import '../../catalogue/screens/catalogue_screen.dart';
import '../../collection/screens/collection_screen.dart';
import '../../settings/screens/settings_screen.dart';
import '../widgets/collection_count_badge.dart';

/// Three tabs behind one NavigationBar.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  void _select(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          const CatalogueScreen(),
          CollectionScreen(onBrowseCatalogue: () => _select(0)),
          const SettingsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _select,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.search),
            label: 'Catalogue',
          ),
          NavigationDestination(
            icon: CollectionCountBadge(
              child: Icon(Icons.library_books_outlined),
            ),
            selectedIcon: CollectionCountBadge(
              child: Icon(Icons.library_books),
            ),
            label: 'My shelf',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
