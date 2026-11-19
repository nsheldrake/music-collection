import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'song_details_screen.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  List<Map<String, dynamic>> _songs = [];

  String _searchQuery = '';
  String _selectedGenre = 'All';
  String _selectedYear = 'All';

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadSongs();
  }

  Future<void> _loadSongs() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await Supabase.instance.client
          .from('songs')
          .select()
          .order('title');

      if (!mounted) return;

      setState(() {
        _songs = List<Map<String, dynamic>>.from(response);
      });
    } catch (error) {
      if (!mounted) return;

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

  List<String> get _genres {
    final genres = _songs
        .map((song) => song['genre']?.toString() ?? '')
        .where((genre) => genre.isNotEmpty)
        .toSet()
        .toList();

    genres.sort();

    return ['All', ...genres];
  }

  List<String> get _years {
    final years = _songs
        .map((song) => song['release_year']?.toString() ?? '')
        .where((year) => year.isNotEmpty)
        .toSet()
        .toList();

    years.sort((a, b) => b.compareTo(a));

    return ['All', ...years];
  }

  List<Map<String, dynamic>> get _filteredSongs {
    return _songs.where((song) {
      final title = song['title'].toString().toLowerCase();
      final artist = song['artist'].toString().toLowerCase();
      final genre = song['genre'].toString();
      final year = song['release_year'].toString();

      final query = _searchQuery.toLowerCase();

      final matchesSearch =
          title.contains(query) || artist.contains(query);

      final matchesGenre =
          _selectedGenre == 'All' || genre == _selectedGenre;

      final matchesYear =
          _selectedYear == 'All' || year == _selectedYear;

      return matchesSearch && matchesGenre && matchesYear;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Could not load songs.'),
            const SizedBox(height: 12),
            Text(_errorMessage!),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadSongs,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    final filteredSongs = _filteredSongs;

    return RefreshIndicator(
      onRefresh: _loadSongs,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Discover Music',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Explore songs and discover new favourites.',
          ),

          const SizedBox(height: 20),

          // Search field
          TextField(
            decoration: InputDecoration(
              hintText: 'Search songs or artists...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
          ),

          const SizedBox(height: 16),

          // Genre and year filters
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedGenre,
                  decoration: const InputDecoration(
                    labelText: 'Genre',
                    border: OutlineInputBorder(),
                  ),
                  items: _genres.map((genre) {
                    return DropdownMenuItem(
                      value: genre,
                      child: Text(genre),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedGenre = value ?? 'All';
                    });
                  },
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedYear,
                  decoration: const InputDecoration(
                    labelText: 'Year',
                    border: OutlineInputBorder(),
                  ),
                  items: _years.map((year) {
                    return DropdownMenuItem(
                      value: year,
                      child: Text(year),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedYear = value ?? 'All';
                    });
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          Text(
            '${filteredSongs.length} songs found',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          // Song cards
          if (filteredSongs.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(
                child: Text('No songs found.'),
              ),
            )
          else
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
                  itemCount: filteredSongs.length,
                  itemBuilder: (context, index) {
                    final song = filteredSongs[index];
                    final cover = song['album_cover']?.toString();

                    return Card(
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => SongDetailsScreen(
                                song: song,
                              ),
                            ),
                          );
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: SizedBox(
                                width: double.infinity,
                                child: cover != null &&
                                        cover.isNotEmpty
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
