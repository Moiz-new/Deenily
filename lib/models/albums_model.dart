// models/music_models.dart
import 'package:flutter/foundation.dart';

/// Top-level response
class AlbumsResponse {
  final bool success;
  final List<Album> albums;

  AlbumsResponse({required this.success, required this.albums});

  factory AlbumsResponse.fromJson(Map<String, dynamic> json) {
    return AlbumsResponse(
      success: json['success'] == true,
      albums: (json['albums'] as List<dynamic>? ?? [])
          .map((e) => Album.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'success': success,
    'albums': albums.map((a) => a.toJson()).toList(),
  };
}

class Album {
  final String id;
  final String title;
  final String? coverImage;
  final List<Song> songs;
  final List<String> tags;
  final dynamic createdBy;
  final int v;

  Album({
    required this.id,
    required this.title,
    this.coverImage,
    required this.songs,
    required this.tags,
    this.createdBy,
    required this.v,
  });

  factory Album.fromJson(Map<String, dynamic> json) {
    return Album(
      id: json['_id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      coverImage: (json['coverImage'] as String?)?.isEmpty == true
          ? null
          : json['coverImage'] as String?,
      songs: (json['songs'] as List<dynamic>? ?? [])
          .map((e) => Song.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      tags: (json['tags'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      createdBy: json['createdBy'],
      v: (json['__v'] is int)
          ? json['__v'] as int
          : int.tryParse('${json['__v']}') ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': id,
    'title': title,
    'coverImage': coverImage ?? '',
    'songs': songs.map((s) => s.toJson()).toList(),
    'tags': tags,
    'createdBy': createdBy,
    '__v': v,
  };
}

class Song {
  final String id;
  final String title;
  final List<Artist> artists;
  final String? coverImage;
  final String? audioUrl;

  Song({
    required this.id,
    required this.title,
    required this.artists,
    this.coverImage,
    this.audioUrl,
  });

  factory Song.fromJson(Map<String, dynamic> json) {
    return Song(
      id: json['_id'] as String? ?? '',
      title: (json['title'] as String?)?.trim() ?? '',
      artists: (json['artists'] as List<dynamic>? ?? [])
          .map((e) => Artist.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      coverImage: (json['coverImage'] as String?)?.isEmpty == true
          ? null
          : json['coverImage'] as String?,
      audioUrl: (json['audioUrl'] as String?)?.isEmpty == true
          ? null
          : json['audioUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': id,
    'title': title,
    'artists': artists.map((a) => a.toJson()).toList(),
    'coverImage': coverImage ?? '',
    'audioUrl': audioUrl ?? '',
  };
}

class Artist {
  final String id;
  final String artistname;
  final String? profileImage;

  Artist({
    required this.id,
    required this.artistname,
    this.profileImage,
  });

  factory Artist.fromJson(Map<String, dynamic> json) {
    return Artist(
      id: json['_id'] as String? ?? '',
      artistname: json['artistname'] as String? ?? '',
      profileImage: (json['profileImage'] as String?)?.isEmpty == true
          ? null
          : json['profileImage'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': id,
    'artistname': artistname,
    'profileImage': profileImage ?? '',
  };
}
