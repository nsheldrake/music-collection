import 'package:supabase_flutter/supabase_flutter.dart';

// Handles database operations for the user's saved songs.
class SongService {
  static final _supabase = Supabase.instance.client;

  // Get the currently logged-in user's ID
  static String get _userId {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('You must be logged in.');
    }

    return user.id;
  }

  // Check whether a song is saved by the user already.
  static Future<bool> isSongSaved(int songId) async {
    final response = await _supabase
        .from('saved_songs')
        .select('song_id')
        .eq('user_id', _userId)
        .eq('song_id', songId)
        .maybeSingle();

    return response != null;
  }

  // Save a song to the current user's library
  static Future<void> saveSong(int songId) async {
    await _supabase.from('saved_songs').upsert(
      {
        'user_id': _userId,
        'song_id': songId,
      },
      onConflict: 'user_id,song_id',
      ignoreDuplicates: true,
    );
  }

  // Remove a song from the current user's library
  static Future<void> removeSong(int songId) async {
    await _supabase
        .from('saved_songs')
        .delete()
        .eq('user_id', _userId)
        .eq('song_id', songId);
  }

  // Load all saved songs, 
  // ordered from most recently saved to the oldest.
  static Future<List<Map<String, dynamic>>> getSavedSongs() async {
    final response = await _supabase
        .from('saved_songs')
        .select('song_id, saved_at, songs(*)')
        .eq('user_id', _userId)
        .order('saved_at', ascending: false);

    return response
        .where((record) => record['songs'] != null)
        .map<Map<String, dynamic>>((record) {
          return Map<String, dynamic>.from(
            record['songs'] as Map,
          );
        })
        .toList();
  }
  // Get multiple songs by their IDs
  static Future<List<Map<String, dynamic>>> getSongsByIds(List<dynamic> songIds) async {
    if (songIds.isEmpty) return [];

    final response = await _supabase
        .from('songs')
        .select()
        .inFilter('id', songIds);

    return List<Map<String, dynamic>>.from(response);
  }
}
