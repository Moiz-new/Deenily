// ==============================================================
// COMPLETE MODEL CODE
// Copy this entire file to: models/searchresult_model.dart
// ==============================================================

class SearchresultModel {
  final String id;
  final String title;
  final List<Artist> artists;
  final List<Tag> tags;
  final String coverImage;
  final String audioUrl;
  final String composer;
  final String lyricist;
  final String producer;
  final List<Genre> genre;
  final String releaseDate;
  final int duration;
  final String language;
  final bool isTrending;
  final int views;
  final DateTime createdAt;

  SearchresultModel({
    required this.id,
    required this.title,
    required this.artists,
    required this.tags,
    required this.coverImage,
    required this.audioUrl,
    required this.composer,
    required this.lyricist,
    required this.producer,
    required this.genre,
    required this.releaseDate,
    required this.duration,
    required this.language,
    required this.isTrending,
    required this.views,
    required this.createdAt,
  });

  factory SearchresultModel.fromJson(Map<String, dynamic> json) {
    return SearchresultModel(
      id: json['_id'] ?? '',
      title: (json['title'] ?? '').toString().trim(),
      artists: (json['artists'] as List<dynamic>? ?? [])
          .map((artistJson) => Artist.fromJson(artistJson))
          .toList(),
      tags: (json['tags'] as List<dynamic>? ?? [])
          .map((tag) => Tag.fromJson(tag))
          .toList(),
      coverImage: (json['coverImage'] ?? '').toString(),
      audioUrl: (json['audioUrl'] ?? '').toString(),
      composer: (json['composer'] ?? '').toString(),
      lyricist: (json['lyricist'] ?? '').toString(),
      producer: (json['producer'] ?? '').toString(),
      genre: (json['genre'] as List<dynamic>? ?? [])
          .map((g) => Genre.fromJson(g))
          .toList(),
      releaseDate: (json['releaseDate'] ?? '').toString(),
      duration: int.tryParse(json['duration']?.toString() ?? '0') ?? 0,
      language: (json['language'] ?? '').toString(),
      isTrending: json['isTrending'] ?? false,
      views: json['views'] ?? 0,
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
    );
  }

}

class Artist {
  final String id;
  final String artistname;
  final String bio;
  final List<ArtistTag> tags;
  final String profileImage;
  final bool isVerified;
  final DateTime createdAt;

  Artist({
    required this.id,
    required this.artistname,
    required this.bio,
    required this.tags,
    required this.profileImage,
    required this.isVerified,
    required this.createdAt,
  });

  factory Artist.fromJson(Map<String, dynamic> json) {
    return Artist(
      id: json['_id'] ?? '',
      artistname: (json['artistname'] ?? '').toString(),
      bio: (json['bio'] ?? '').toString(),
      tags: (json['tags'] as List<dynamic>? ?? [])
          .map((tag) => ArtistTag.fromJson(tag))
          .toList(),
      profileImage: (json['profileImage'] ?? '').toString(),
      isVerified: json['isVerified'] ?? false,
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
    );
  }
}

class ArtistTag {
  final String id;
  final String display;

  ArtistTag({
    required this.id,
    required this.display,
  });

  factory ArtistTag.fromJson(Map<String, dynamic> json) {
    return ArtistTag(
      id: json['_id'] ?? '',
      display: (json['display'] ?? '').toString(),
    );
  }
}

class Tag {
  final String id;
  final String display;

  Tag({
    required this.id,
    required this.display,
  });

  factory Tag.fromJson(Map<String, dynamic> json) {
    return Tag(
      id: json['_id'] ?? '',
      display: (json['display'] ?? '').toString(),
    );
  }
}

class Genre {
  final String id;
  final String display;

  Genre({
    required this.id,
    required this.display,
  });

  factory Genre.fromJson(Map<String, dynamic> json) {
    return Genre(
      id: json['_id'] ?? '',
      display: (json['display'] ?? '').toString(),
    );
  }
}