import 'dart:convert';

/// Top-level helper
AllFavoriteSongs allFavoriteSongsFromJson(String str) =>
    AllFavoriteSongs.fromJson(json.decode(str));

String allFavoriteSongsToJson(AllFavoriteSongs data) =>
    json.encode(data.toJson());

class AllFavoriteSongs {
  final bool success;
  final List<Song> songs;

  AllFavoriteSongs({
    required this.success,
    required this.songs,
  });

  factory AllFavoriteSongs.fromJson(Map<String, dynamic> json) =>
      AllFavoriteSongs(
        success: json['success'] ?? false,
        songs: (json['songs'] as List<dynamic>? ?? [])
            .map((e) => Song.fromJson(e))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
    'success': success,
    'songs': songs.map((x) => x.toJson()).toList(),
  };
}

class Song {
  final String id;
  final String title;
  final List<Artist> artists;
  final List<String> tags;
  final String coverImage;
  final String audioUrl;
  final int views;
  final DateTime createdAt;

  Song({
    required this.id,
    required this.title,
    required this.artists,
    required this.tags,
    required this.coverImage,
    required this.audioUrl,
    required this.views,
    required this.createdAt,
  });

  factory Song.fromJson(Map<String, dynamic> json) => Song(
    id: json['_id'] ?? '',
    title: json['title'] ?? '',
    artists: (json['artists'] as List<dynamic>? ?? [])
        .map((a) => Artist.fromJson(a))
        .toList(),
    tags: List<String>.from(json['tags'] ?? []),
    coverImage: json['coverImage'] ?? '',
    audioUrl: json['audioUrl'] ?? '',
    views: json['views'] ?? 0,
    createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
  );

  Map<String, dynamic> toJson() => {
    '_id': id,
    'title': title,
    'artists': artists.map((a) => a.toJson()).toList(),
    'tags': tags,
    'coverImage': coverImage,
    'audioUrl': audioUrl,
    'views': views,
    'createdAt': createdAt.toIso8601String(),
  };
}

class Artist {
  final String id;
  final String artistName;
  final String bio;

  Artist({
    required this.id,
    required this.artistName,
    required this.bio,
  });

  factory Artist.fromJson(Map<String, dynamic> json) => Artist(
    id: json['_id'] ?? '',
    artistName: json['artistname'] ?? '',
    bio: json['bio'] ?? '',
  );

  Map<String, dynamic> toJson() => {
    '_id': id,
    'artistname': artistName,
    'bio': bio,
  };
}
