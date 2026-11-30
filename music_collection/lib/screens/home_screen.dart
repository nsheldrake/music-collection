import 'package:flutter/material.dart';

import '../services/song_service.dart';
import 'song_details_screen.dart';
import '../widgets/hover_card.dart';

// Main dashboard containing recently saved songs and shortcuts.
class HomeScreen extends StatefulWidget {
  // Callback functions used to navigate to other screens.
  // These are passed from AppShell, which controls navigation.
  final VoidCallback onLibrary;
  final VoidCallback onPlaylists;
  final VoidCallback onStatistics;

  const HomeScreen({
    super.key,
    required this.onLibrary,
    required this.onPlaylists,
    required this.onStatistics,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Store the five most recently saved songs retrieved from Supabase.
  List<Map<String, dynamic>> _recentSongs = [];

  // Track whether the app is currently loading saved songs.
  bool _isLoading = true;
  // Store an error message if retrieving songs fails.
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadRecentSongs();
  }

  // Load the five most recently saved songs from Supabase.
  Future<void> _loadRecentSongs() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Retrieve saved songs using the shared database service.
      // The service returns songs ordered by save date, newest first.
      final savedSongs = await SongService.getSavedSongs();

      // Stop if the screen has been removed while loading.
      if (!mounted) return;

      // Store only the first five songs and update the interface.
      setState(() {
        _recentSongs = savedSongs.take(5).toList();
      });
    } catch (error) {
      // Stop if the screen is no longer active.
      if (!mounted) return;

      // Save the error message so it can be displayed to the user.
      setState(() {
        _errorMessage = error.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Open Song Details and refresh when returning to Home.
  Future<void> _openSong(Map<String, dynamic> song) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SongDetailsScreen(song: song),
      ),
    );

    if (mounted) {
      await _loadRecentSongs();
    }
  }

  // Build the main Home screen interface.
  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _loadRecentSongs,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Main welcome headline displayed at the top of Home.
          const Text(
            'Welcome to Music Collection!',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),
          // Short introduction displayed below the headline.
          const Text(
            'Your personal music collection, all in one place.',
          ),

          const SizedBox(height: 32),

          // Recently saved songs section
          const Text(
            'Recently Saved Songs',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 16),

          // Display the recent songs, loading indicator,
          // error message, or empty library message.
          _buildRecentSongs(),

          const SizedBox(height: 32),

          // Quick navigation section
          const Text(
            'Quick Access',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 16),

          // Shortcut button that opens the Library tab.
          _shortcutButton(
            icon: Icons.library_music,
            title: 'Go to Library',
            onPressed: widget.onLibrary,
          ),

          const SizedBox(height: 12),

          // Shortcut button that opens the Playlists tab.
          _shortcutButton(
            icon: Icons.queue_music,
            title: 'Go to Playlists',
            onPressed: widget.onPlaylists,
          ),

          const SizedBox(height: 12),

          // Shortcut button that opens the Statistics screen.
          _shortcutButton(
            icon: Icons.bar_chart,
            title: 'View Statistics',
            onPressed: widget.onStatistics,
          ),
        ],
      ),
    );
  }

  // Build the Recently Saved Songs section.
  // The displayed content depends on the current loading state.
  Widget _buildRecentSongs() {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    // Display an error message if the database request fails.
    if (_errorMessage != null) {
      return Column(
        children: [
          const Text('Unable to load recently saved songs.'),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: _loadRecentSongs,
            child: const Text('Retry'),
          ),
        ],
      );
    }

    // Display an empty-state message if no songs have been saved.
    if (_recentSongs.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Center(
            child: Text(
              'No saved songs yet. Visit Discover to add some!',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    // Display up to five songs in newest-first order.
    return Column(
      children: _recentSongs.map((song) {
        final cover = song['album_cover']?.toString() ?? '';

        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: HoverCard(
            child: Card(
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                onTap: () => _openSong(song),

            // Album cover thumbnail
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                width: 52,
                height: 52,
                child: cover.isNotEmpty
                    ? Image.network(
                        cover,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stack) {
                          return const Icon(Icons.music_note);
                        },
                      )
                    : const Icon(Icons.music_note),
              ),
            ),

            // Song title and artist
            title: Text(
              song['title']?.toString() ?? 'Unknown Song',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),

            subtitle: Text(
              song['artist']?.toString() ?? 'Unknown Artist',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),

            trailing: const Icon(Icons.chevron_right),
          ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // Reusable shortcut button for navigating between screens.
  Widget _shortcutButton({
    required IconData icon,
    required String title,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(title),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(
            vertical: 18,
            horizontal: 16,
          ),
          alignment: Alignment.centerLeft,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
