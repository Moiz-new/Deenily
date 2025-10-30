import 'dart:convert';

/// Top-level response model
class ArtistsResponse {
  final bool success;
  final List<Artist> artists;

  ArtistsResponse({
    required this.success,
    required this.artists,
  });

  factory ArtistsResponse.fromJson(Map<String, dynamic> json) {
    return ArtistsResponse(
      success: json['success'] ?? false,
      artists: (json['artists'] as List<dynamic>)
          .map((e) => Artist.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'success': success,
    'artists': artists.map((e) => e.toJson()).toList(),
  };
}

/// Artist model class
class Artist {
  final String id;
  final String artistname;
  final String bio;
  final List<String> tags;
  final String profileImage;
  final List<Song> songs;
  final List<dynamic> albums; // can later convert to Album model
  final List<Follower> followers;
  final bool isVerified;
  final DateTime createdAt;
  final int v;
  bool isFollowed;

  Artist({
    required this.id,
    required this.artistname,
    required this.bio,
    required this.tags,
    required this.profileImage,
    required this.songs,
    required this.albums,
    required this.followers,
    required this.isVerified,
    required this.createdAt,
    required this.v,
    this.isFollowed = false,
  });

  factory Artist.fromJson(Map<String, dynamic> json) {
    return Artist(
      id: json['_id'] ?? '',
      artistname: json['artistname'] ?? '',
      bio: json['bio'] ?? '',
      tags: (json['tags'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList() ??
          [],
      profileImage: json['profileImage'] ?? '',
      songs: (json['songs'] as List<dynamic>?)
          ?.map((e) => Song.fromJson(e))
          .toList() ??
          [],
      albums: json['albums'] ?? [],
      followers: (json['followers'] as List<dynamic>?)
          ?.map((e) => Follower.fromJson(e))
          .toList() ??
          [],
      isVerified: json['isVerified'] ?? false,
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      v: json['__v'] ?? 0,
      isFollowed: json['is_followed'] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': id,
    'artistname': artistname,
    'bio': bio,
    'tags': tags,
    'profileImage': profileImage,
    'songs': songs.map((e) => e.toJson()).toList(),
    'albums': albums,
    'followers': followers,
    'isVerified': isVerified,
    'createdAt': createdAt.toIso8601String(),
    '__v': v,
    'is_followed': isFollowed,
  };
}

/// Song model class
class Song {
  final String id;
  final String title;
  final List<ArtistMini> artists;
  final String audioUrl;
  final int views;
  final String coverImage; // added

  Song({
    required this.id,
    required this.title,
    required this.artists,
    required this.audioUrl,
    required this.views,
    required this.coverImage, // added
  });

  factory Song.fromJson(Map<String, dynamic> json) {
    return Song(
      id: json['_id'] ?? '',
      title: json['title'] ?? '',
      artists: (json['artists'] as List<dynamic>?)
          ?.map((e) => ArtistMini.fromJson(e))
          .toList() ??
          [],
      audioUrl: json['audioUrl'] ?? '',
      views: json['views'] ?? 0,
      coverImage: json['coverImage'] ?? '', // added
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': id,
    'title': title,
    'artists': artists.map((e) => e.toJson()).toList(),
    'audioUrl': audioUrl,
    'views': views,
    'coverImage': coverImage, // added
  };
}

/// A lightweight artist model used inside a Song class
class ArtistMini {
  final String id;
  final String artistname;
  final String profileImage;

  ArtistMini({
    required this.id,
    required this.artistname,
    required this.profileImage,
  });

  factory ArtistMini.fromJson(Map<String, dynamic> json) {
    return ArtistMini(
      id: json['_id'] ?? '',
      artistname: json['artistname'] ?? '',
      profileImage: json['profileImage'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': id,
    'artistname': artistname,
    'profileImage': profileImage,
  };
}

class Follower {
  final String id;
  final String username;
  final String profileImage;

  Follower({
    required this.id,
    required this.username,
    required this.profileImage,
  });

  factory Follower.fromJson(Map<String, dynamic> json) {
    return Follower(
      id: json['_id'] ?? '',
      username: json['username'] ?? '',
      profileImage: json['profileImage'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': id,
    'username': username,
    'profileImage': profileImage,
  };
}



/// Quick helpers
ArtistsResponse artistsResponseFromJson(String str) =>
    ArtistsResponse.fromJson(json.decode(str));

String artistsResponseToJson(ArtistsResponse data) =>
    json.encode(data.toJson());
