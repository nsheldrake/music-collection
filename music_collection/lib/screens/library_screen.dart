import 'package:flutter/material.dart';

import '../services/song_service.dart';
import 'song_details_screen.dart';
import '../widgets/hover_card.dart';

// This screen displays all the users saved songs.
class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  // Store saved songs.
  List<Map<String, dynamic>> _savedSongs = [];

  // Trackers for loading status and error message.
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadSavedSongs();
  }

  // Load the users saved songs when the screen is initiated.
  Future<void> _loadSavedSongs() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    // Get the users saved songs from Supabase.
    try {
      final songs = await SongService.getSavedSongs();

      if (!mounted) return;

      setState(() {
        _savedSongs = songs;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = error.toString();
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // Navigate to the selected songs detail screen.
  Future<void> _openSong(Map<String, dynamic> song) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SongDetailsScreen(
          song: song,
        ),
      ),
    );

    // Refresh the Library when returning from Song Details
    if (mounted) {
      await _loadSavedSongs();
    }
  }

  // Display a loading symbol when loading saved songs.
  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    // Display an error message and retry button if loading fails.
    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Could not load your library.'),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(_errorMessage!),
            ),
            ElevatedButton(
              onPressed: _loadSavedSongs,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadSavedSongs,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Your Library',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          // Display total saved songs count.
          Text(
            '${_savedSongs.length} saved songs',
          ),

          const SizedBox(height: 20),

          // If there is no saved songs then display a corresponding message.
          if (_savedSongs.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 80),
              child: Column(
                children: [
                  Icon(
                    Icons.library_music_outlined,
                    size: 75,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 20),
                  Text(
                    'Your library is empty.',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Discover songs and save them to your library.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            // Display the saved songs in a grid layout.
            LayoutBuilder(
              builder: (context, constraints) {
                final columns =
                    (constraints.maxWidth / 180).floor().clamp(2, 5);

                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate:
                      SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.75,
                  ),
                  itemCount: _savedSongs.length,
                  itemBuilder: (context, index) {
                    final song = _savedSongs[index];
                    final cover =
                        song['album_cover']?.toString() ?? '';

                    // Display card for each song.
                    return HoverCard(
                      child: Card(
                        margin: EdgeInsets.zero,
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                        // Navigate to detail page when selected.
                        onTap: () => _openSong(song),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              // Display album cover.
                              child: SizedBox(
                                width: double.infinity,
                                child: cover.isNotEmpty
                                    ? Image.network(
                                        cover,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (context, error, stack) {
                                          return const Icon(
                                            Icons.music_note,
                                            size: 60,
                                          );
                                        },
                                      )
                                    : const Icon(
                                        Icons.music_note,
                                        size: 60,
                                      ),
                              ),
                            ),

                            Padding(
                              padding: const EdgeInsets.all(8),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                // Display song title and artist.
                                children: [
                                  Text(
                                    song['title'].toString(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    song['artist'].toString(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    );
                  },
                );
              },
            ),
        ],
      ),
    );
  }
}
