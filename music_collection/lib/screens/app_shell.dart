import 'package:flutter/material.dart';

import 'discover_screen.dart';
import 'home_screen.dart';
import 'library_screen.dart';
import 'settings_screen.dart';
import 'playlists_screen.dart';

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
      // Home screen with shortcuts to Library, Playlists, and Statistics.
      case 0:
        return HomeScreen(
        onLibrary: () => _navigateToTab(1),
        onPlaylists: () => _navigateToTab(3),
        onStatistics: _showStatistics,
      );
      // Library screen
      case 1:
        return const LibraryScreen();
      // Discover screen
      case 2:
        return const DiscoverScreen();
      // Placeholder for playlists screen
      // Playlists screen
      case 3:
        return const PlaylistsScreen();
      default:
        // Home screen with shortcuts to Library, Playlists, and Statistics.
        return HomeScreen(
        onLibrary: () => _navigateToTab(1),
        onPlaylists: () => _navigateToTab(3),
        onStatistics: _showStatistics,
      );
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
        builder: (context) => const SettingsScreen(),
      ),
    );
  }

  // Switch to the selected bottom navigation tab.
  void _navigateToTab(int index) {
    setState(() {
      _selectedIndex = index;
    });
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
      // (contains home, library, discover, and playlist.dart page buttons).
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _navigateToTab,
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

