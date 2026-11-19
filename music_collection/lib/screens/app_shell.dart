import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'discover_screen.dart';
import 'home_screen.dart';
import 'library_screen.dart';

// Navigation layout.
// Including the bottom navigation bar and top app bar.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  // Page titles.
  final List<String> _titles = [
    'Home',
    'Library',
    'Discover',
    'Playlists',
  ];

  // Return the screen connected to the selected nav bar button.
  Widget _getPage() {
    switch (_selectedIndex) {
      case 0:
        return const HomeScreen();
      case 1:
        return const LibraryScreen();
      case 2:
        return const DiscoverScreen();
      case 3:
        return const Center(
          child: Text('Playlists - Coming Soon'),
        );
      default:
        return const HomeScreen();
    }
  }

  // Open the statistics screen.
  void _showStatistics() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const _PlaceholderScreen(
          title: 'Statistics',
          message: 'Your music statistics will appear here.',
        ),
      ),
    );
  }

  // Open the settings screen.
  void _showSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const _SettingsPlaceholder(),
      ),
    );
  }

  // Top app bar (contains statistics and settings page buttons).
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart),
            tooltip: 'Statistics',
            onPressed: _showStatistics,
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
            onPressed: _showSettings,
          ),
        ],
      ),

      // Display selected screen.
      body: _getPage(),

      // Bottom navigation bar.
      // (contains home, library, discover, and playlist page buttons).
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.library_music_outlined),
            selectedIcon: Icon(Icons.library_music),
            label: 'Library',
          ),
          NavigationDestination(
            icon: Icon(Icons.search),
            label: 'Discover',
          ),
          NavigationDestination(
            icon: Icon(Icons.queue_music),
            label: 'Playlists',
          ),
        ],
      ),
    );
  }
}

class _PlaceholderScreen extends StatelessWidget {
  final String title;
  final String message;

  const _PlaceholderScreen({
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {},
          ),
        ],
      ),
      body: Center(
        child: Text(message),
      ),
    );
  }
}

class _SettingsPlaceholder extends StatelessWidget {
  const _SettingsPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart),
            onPressed: () {},
          ),
          const IconButton(
            icon: Icon(Icons.settings),
            onPressed: null,
          ),
        ],
      ),
      body: Column(
        children: [
          const Expanded(
            child: Center(
              child: Text('Theme settings - Coming Soon'),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Exit'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Save'),
                  ),
                ),
              ],
            ),
          ),

          TextButton.icon(
            onPressed: () async {
              await Supabase.instance.client.auth.signOut();

              if (context.mounted) {
                Navigator.pop(context);
              }
            },
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
          ),

          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
