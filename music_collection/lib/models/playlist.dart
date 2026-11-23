class Playlist {
  final String id;
  final String name;
  final String userId;
  final DateTime createdAt;
  final List<String> songIds; // list of song IDs in this playlist

  Playlist({
    required this.id,
    required this.name,
    required this.userId,
    required this.createdAt,
    this.songIds = const [],
  });

  factory Playlist.fromMap(Map<String, dynamic> map) {
    return Playlist(
      id: map['id'] as String,
      name: map['name'] as String,
      userId: map['user_id'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      songIds: List<String>.from(map['song_ids'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'user_id': userId,
      'created_at': createdAt.toIso8601String(),
      'song_ids': songIds,
    };
  }

  Playlist copyWith({
    String? name,
    List<String>? songIds,
  }) {
    return Playlist(
      id: id,
      name: name ?? this.name,
      userId: userId,
      createdAt: createdAt,
      songIds: songIds ?? this.songIds,
    );
  }
}