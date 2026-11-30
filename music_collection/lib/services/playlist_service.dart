import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/playlist.dart';

class PlaylistService {
  final _supabase = Supabase.instance.client;

  // Get all playlists for the current user
  Future<List<Playlist>> getUserPlaylists() async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return [];

    final response = await _supabase
        .from('playlists')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return (response as List)
        .map((item) => Playlist.fromMap(item))
        .toList();
  }

  // Create a new playlist
  Future<Playlist?> createPlaylist(String name) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return null;

    final response = await _supabase
        .from('playlists')
        .insert({
      'name': name,
      'user_id': userId,
      'song_ids': [],
    })
        .select()
        .single();

    return Playlist.fromMap(response);
  }

  // Rename a playlist
  Future<void> renamePlaylist(String playlistId, String newName) async {
    await _supabase
        .from('playlists')
        .update({'name': newName})
        .eq('id', playlistId);
  }

  // Delete a playlist
  Future<void> deletePlaylist(String playlistId) async {
    await _supabase
        .from('playlists')
        .delete()
        .eq('id', playlistId);
  }

  // Add a song to a playlist (prevents duplicates)
  Future<void> addSongToPlaylist(String playlistId, String songId) async {
    final playlist = await _getPlaylistById(playlistId);
    if (playlist == null) return;

    // Already in the playlist? Do nothing.
    if (playlist.songIds.contains(songId)) {
      return;
    }

    final updatedIds = [...playlist.songIds, songId];
    await _supabase
        .from('playlists')
        .update({'song_ids': updatedIds})
        .eq('id', playlistId);
  }

  // Remove a song from a playlist
  Future<void> removeSongFromPlaylist(String playlistId, String songId) async {
    final playlist = await _getPlaylistById(playlistId);
    if (playlist == null) return;

    final updatedIds = playlist.songIds.where((id) => id != songId).toList();
    await _supabase
        .from('playlists')
        .update({'song_ids': updatedIds})
        .eq('id', playlistId);
  }

  Future<Playlist?> _getPlaylistById(String id) async {
    final response = await _supabase
        .from('playlists')
        .select()
        .eq('id', id)
        .maybeSingle();

    if (response == null) return null;
    return Playlist.fromMap(response);
  }
}