// lib/modules/library/model/playlist_songs_response.dart

import 'package:deenily/models/songs_model.dart';
import 'package:deenily/models/now_playing_model.dart';
import 'package:flutter/material.dart';

class PlaylistSongsResponse {
  final bool success;
  final PlaylistSongs data;

  PlaylistSongsResponse({
    required this.success,
    required this.data,
  });

  factory PlaylistSongsResponse.fromJson(Map<String, dynamic> json) {
    return PlaylistSongsResponse(
      success: json['success'] as bool,
      data: PlaylistSongs.fromJson(json['data'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'data': data.toJson(),
    };
  }
}

class PlaylistSongs {
  final String id;
  final String name;
  final String createdBy;
  final List<UserSong> songs;
  final DateTime createdAt;
  final int v;

  PlaylistSongs({
    required this.id,
    required this.name,
    required this.createdBy,
    required this.songs,
    required this.createdAt,
    required this.v,
  });

  factory PlaylistSongs.fromJson(Map<String, dynamic> json) {
    var songsJson = json['songs'] as List<dynamic>? ?? [];
    List<UserSong> songsList =
    songsJson.map((e) => UserSong.fromJson(e as Map<String, dynamic>)).toList();

    return PlaylistSongs(
      id: json['_id'] ?? '',
      name: json['name'] ?? 'Unknown',
      createdBy: json['createdBy'] ?? '',
      songs: songsList,
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      v: json['__v'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'createdBy': createdBy,
      'songs': songs.map((e) => e.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      '__v': v,
    };
  }
}

class UserSong {
  final String id;
  final String title;
  final List<String> artists;
  final List<String> tags;
  final String? coverImage;
  final String? audioUrl;
  final int views;
  final DateTime createdAt;

  UserSong({
    required this.id,
    required this.title,
    required this.artists,
    required this.tags,
    this.coverImage,
    this.audioUrl,
    required this.views,
    required this.createdAt,
  });

  factory UserSong.fromJson(Map<String, dynamic> json) {
    // Debug logging
    debugPrint('UserSong.fromJson: ${json['title']}');
    debugPrint('  audioUrl from JSON: ${json['audioUrl']}');

    List<String> artistNames = [];
    if (json['artists'] != null) {
      var list = json['artists'] as List<dynamic>;
      for (var item in list) {
        if (item is Map<String, dynamic> && item['artistname'] != null) {
          artistNames.add(item['artistname']);
        }
      }
    }

    return UserSong(
      id: json['_id'] ?? '',
      title: json['title'] ?? 'Unknown',
      artists: artistNames,
      tags: List<String>.from(json['tags'] ?? []),
      coverImage: json['coverImage'] as String?,
      audioUrl: json['audioUrl'] as String?,
      views: json['views'] ?? 0,
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'title': title,
      'artists': artists,
      'tags': tags,
      'coverImage': coverImage,
      'audioUrl': audioUrl,
      'views': views,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // ADD THIS METHOD - Convert UserSong to NowPlayingSong
  NowPlayingSong toNowPlayingSong() {
    debugPrint('UserSong.toNowPlayingSong:');
    debugPrint('  ID: $id');
    debugPrint('  Title: $title');
    debugPrint('  AudioURL: $audioUrl');
    debugPrint('  Artists: $artists');

    // Validate audio URL
    if (audioUrl == null || audioUrl!.isEmpty) {
      debugPrint('  ERROR: Audio URL is null or empty!');
      throw Exception('Invalid audio URL for song: $title');
    }

    return NowPlayingSong(
      id: id,
      title: title,
      audioUrl: audioUrl!,
      coverImage: coverImage ?? '',
      artists: artists.join(', '),
    );
  }
}

// Keep your existing extension
extension UserSongMapper on UserSong {
  Song toSong() {
    return Song(
      id: id,
      title: title,
      coverImage: coverImage ?? '',
      audioUrl: audioUrl ?? '',
      artists: artists.join(', '),
      tags: tags,
      views: views,
      createdAt: createdAt,
    );
  }
}