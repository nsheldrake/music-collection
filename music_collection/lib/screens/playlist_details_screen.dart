import 'package:flutter/material.dart';
import '../models/playlist.dart';
import '../services/playlist_service.dart';
import '../services/song_service.dart';
import 'song_details_screen.dart';

class PlaylistDetailsScreen extends StatefulWidget {
  final Playlist playlist;

  const PlaylistDetailsScreen({
    super.key,
    required this.playlist,
  });

  @override
  State<PlaylistDetailsScreen> createState() => _PlaylistDetailsScreenState();
}

class _PlaylistDetailsScreenState extends State<PlaylistDetailsScreen> {
  final PlaylistService _playlistService = PlaylistService();

  late Playlist _playlist;
  List<Map<String, dynamic>> _songs = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _playlist = widget.playlist;
    _loadSongs();
  }

  Future<void> _loadSongs() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Refresh playlist data
      final playlists = await _playlistService.getUserPlaylists();
      final updated = playlists.firstWhere(
            (p) => p.id == _playlist.id,
        orElse: () => _playlist,
      );
      _playlist = updated;

      if (_playlist.songIds.isEmpty) {
        setState(() {
          _songs = [];
          _isLoading = false;
        });
        return;
      }

      final songs = await SongService.getSongsByIds(_playlist.songIds);

      setState(() {
        _songs = songs;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _removeSong(dynamic songId) async {
    try {
      await _playlistService.removeSongFromPlaylist(
        _playlist.id,
        songId.toString(),
      );

      setState(() {
        _songs.removeWhere((song) => song['id'].toString() == songId.toString());
        _playlist = _playlist.copyWith(
          songIds: _playlist.songIds
              .where((id) => id.toString() != songId.toString())
              .toList(),
        );
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Song removed from playlist')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to remove song: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_playlist.name),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            Text('Error loading songs'),
            const SizedBox(height: 8),
            Text(_error!, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _loadSongs,
              child: const Text('Retry'),
            ),
          ],
        ),
      )
          : _songs.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.music_off, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 16),
            const Text(
              'No songs in this playlist',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Text(
              'Add songs from Discover or Library',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _songs.length,
        itemBuilder: (context, index) {
          final song = _songs[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: song['album_cover'] != null &&
                  song['album_cover'].toString().isNotEmpty
                  ? ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.network(
                  song['album_cover'],
                  width: 50,
                  height: 50,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                  const Icon(Icons.music_note, size: 40),
                ),
              )
                  : const Icon(Icons.music_note, size: 40),
              title: Text(song['title'] ?? 'Unknown Title'),
              subtitle: Text(song['artist'] ?? 'Unknown Artist'),
              trailing: IconButton(
                icon: const Icon(Icons.remove_circle_outline),
                color: Colors.redAccent,
                onPressed: () => _removeSong(song['id']),
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SongDetailsScreen(song: song),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}