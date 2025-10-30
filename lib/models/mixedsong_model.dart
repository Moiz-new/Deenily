// mixed_song_model.dart
class MixedSongResponse {
  final bool success;
  final List<MixedSong> mixed;

  MixedSongResponse({required this.success, required this.mixed});

  factory MixedSongResponse.fromJson(Map<String, dynamic> json) {
    return MixedSongResponse(
      success: json['success'],
      mixed: (json['mixed'] as List)
          .map((e) => MixedSong.fromJson(e))
          .toList(),
    );
  }
}

class MixedSong {
  final String id;
  final String title;
  final List<Song> songs;
  final List<dynamic> artists; // currently empty
  final String coverImage;

  MixedSong({
    required this.id,
    required this.title,
    required this.songs,
    required this.artists,
    required this.coverImage,
  });

  factory MixedSong.fromJson(Map<String, dynamic> json) {
    return MixedSong(
      id: json['_id'],
      title: json['title'],
      songs: (json['songs'] as List).map((e) => Song.fromJson(e)).toList(),
      artists: json['artists'] ?? [],
      coverImage: json['coverImage'] ?? '',
    );
  }
}

class Song {
  final String id;
  final String title;
  final List<Artist> artists;
  final String coverImage;
  final String audioUrl;

  Song({
    required this.id,
    required this.title,
    required this.artists,
    required this.coverImage,
    required this.audioUrl,
  });

  factory Song.fromJson(Map<String, dynamic> json) {
    return Song(
      id: json['_id'],
      title: json['title'],
      artists: (json['artists'] as List)
          .map((e) => Artist.fromJson(e))
          .toList(),
      coverImage: json['coverImage'] ?? '',
      audioUrl: json['audioUrl'] ?? '',
    );
  }
}

class Artist {
  final String id;
  final String artistName;
  final String profileImage;

  Artist({
    required this.id,
    required this.artistName,
    required this.profileImage,
  });

  factory Artist.fromJson(Map<String, dynamic> json) {
    return Artist(
      id: json['_id'],
      artistName: json['artistname'],
      profileImage: json['profileImage'] ?? '',
    );
  }
}
