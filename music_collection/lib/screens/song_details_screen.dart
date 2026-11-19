import 'package:flutter/material.dart';

import '../services/song_service.dart';

// This screen displays all the information about a selected song,
// and contains buttons to save or remove the song from a users library.
class SongDetailsScreen extends StatefulWidget {
  // Store the selected song.
  final Map<String, dynamic> song;

  const SongDetailsScreen({
    super.key,
    required this.song,
  });

  @override
  State<SongDetailsScreen> createState() =>
      _SongDetailsScreenState();
}

class _SongDetailsScreenState extends State<SongDetailsScreen> {
  // Trackers for whether a song is saved, loading, or being updated.
  bool _isSaved = false;
  bool _isLoading = true;
  bool _isUpdating = false;

  // Get a songs ID from the database.
  int get _songId => (widget.song['id'] as num).toInt();

  @override
  void initState() {
    super.initState();
    _checkSavedStatus();
  }

  // Check saved status when the screen is initiated.
  Future<void> _checkSavedStatus() async {
    try {
      final saved = await SongService.isSongSaved(_songId);

      if (!mounted) return;

      setState(() {
        _isSaved = saved;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() => _isLoading = false);
      _showMessage('Could not check saved status: $error');
    }
  }

  // Toggle between saving or removing a song from a users library,
  // depending if the user has saved the song already.
  Future<void> _toggleSaved() async {
    if (_isUpdating || _isLoading) return;

    setState(() => _isUpdating = true);

    // Save or remove the selected song.
    try {
      if (_isSaved) {
        // Remove the song.
        await SongService.removeSong(_songId);
      } else {
        // Save the song.
        await SongService.saveSong(_songId);
      }

      if (!mounted) return;

      setState(() => _isSaved = !_isSaved);

      // Display a message when a song is saved or removed or if an error occurs.
      _showMessage(
        _isSaved
            ? 'Song added to your library!'
            : 'Song removed from your library.',
      );
    } catch (error) {
      _showMessage('Unable to update library: $error');
    } finally {
      if (mounted) {
        setState(() => _isUpdating = false);
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final song = widget.song;
    final cover = song['album_cover']?.toString() ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Song Details'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 550),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              // Album cover.
              AspectRatio(
                aspectRatio: 1,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: cover.isNotEmpty
                      ? Image.network(
                          cover,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stack) {
                            return const _CoverPlaceholder();
                          },
                        )
                      : const _CoverPlaceholder(),
                ),
              ),

              const SizedBox(height: 24),

              // Song title.
              Text(
                song['title']?.toString() ?? 'Unknown Song',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              // Artist.
              Text(
                song['artist']?.toString() ?? 'Unknown Artist',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 28),

              // Song information.
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _informationRow(
                        'Genre',
                        song['genre']?.toString() ?? 'Unknown',
                      ),
                      const Divider(),
                      _informationRow(
                        'Release Year',
                        song['release_year']?.toString() ??
                            'Unknown',
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Save/Unsave button.
              FilledButton.icon(
                onPressed: (_isLoading || _isUpdating)
                    ? null
                    : _toggleSaved,
                icon: _isUpdating || _isLoading
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : Icon(
                        _isSaved
                            ? Icons.favorite
                            : Icons.favorite_border,
                      ),
                label: Text(
                  _isLoading
                      ? 'Checking Library...'
                      : _isSaved
                          ? 'Remove from Library'
                          : 'Save to Library',
                ),
              ),

              const SizedBox(height: 12),

              // Playlist placeholder button.
              OutlinedButton.icon(
                onPressed: null,
                icon: const Icon(Icons.playlist_add),
                label: const Text('Add to Playlist (Coming Soon)'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Formatted row for displaying information.
  Widget _informationRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}

// Album cover placeholder for unavailable album covers.
class _CoverPlaceholder extends StatelessWidget {
  const _CoverPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const Center(
        child: Icon(
          Icons.music_note,
          size: 100,
        ),
      ),
    );
  }
}
