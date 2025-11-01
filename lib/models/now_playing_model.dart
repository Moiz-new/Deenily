// Import models with aliases to avoid conflicts
import 'package:deenily/models/artist_model.dart' as artistModel;
import 'package:deenily/models/all_favoritesong_model.dart' as favSongModel;
import 'package:deenily/models/albums_model.dart' as albumModel;
import 'package:deenily/models/songs_model.dart' as allSongModel;
import 'package:deenily/models/dashboard_tagmodel.dart' as tagModel;
import 'package:deenily/models/tranding_songs_model.dart' as trandingModel;
import 'package:deenily/models/user_following_artists_model.dart' as userfollowingModel;
import 'package:deenily/models/mixedsong_model.dart' as mixedModel;
import 'package:deenily/models/searchresult_model.dart' as searchModel;
import 'package:deenily/models/userplaylist_model.dart' as userPlaylistModel;
import 'package:flutter/material.dart';

import 'SearchResultResponse.dart' as searchModel;

/// A unified song model for "Now Playing" screen, regardless of origin
class NowPlayingSong {
  final String id;
  final String title;
  final String audioUrl;
  final String coverImage;
  final String artists; // comma separated string for display

  NowPlayingSong({
    required this.id,
    required this.title,
    required this.audioUrl,
    required this.coverImage,
    required this.artists,
  });

  /// Factory for All Songs API model
  factory NowPlayingSong.fromAllModel(allSongModel.Song s) {
    return NowPlayingSong(
      id: s.id,
      title: s.title,
      audioUrl: s.audioUrl,
      coverImage: s.coverImage,
      artists: s.artists,
    );
  }

  /// Factory for Album Songs API model
  factory NowPlayingSong.fromAlbumModel(albumModel.Song s) {
    final artistsStr = (s.artists).map((a) => a.artistname).join(', ');
    return NowPlayingSong(
      id: s.id,
      title: s.title,
      audioUrl: s.audioUrl ?? '',
      coverImage: s.coverImage ?? '',
      artists: artistsStr,
    );
  }

  /// Factory for Artist Songs API model
  factory NowPlayingSong.fromArtistModel(artistModel.Song s) {
    final artistsStr = (s.artists).map((a) => a.artistname).join(', ');
    return NowPlayingSong(
      id: s.id,
      title: s.title,
      audioUrl: s.audioUrl,
      coverImage: s.coverImage,
      artists: artistsStr,
    );
  }

  /// Factory for Favorite Songs API model
  factory NowPlayingSong.fromFavModel(favSongModel.Song s) {
    final artistsStr = (s.artists).map((a) => a.artistName).join(', ');
    return NowPlayingSong(
      id: s.id,
      title: s.title,
      audioUrl: s.audioUrl,
      coverImage: s.coverImage,
      artists: artistsStr,
    );
  }

  /// Factory for Tag Songs API model
  factory NowPlayingSong.fromTagModel(tagModel.SongData s) {
    final artistsStr = (s.artists != null && s.artists!.isNotEmpty)
        ? s.artists!.map((a) => a.artistname ?? '').where((n) => n.isNotEmpty).join(', ')
        : 'Unknown Artist';

    return NowPlayingSong(
      id: s.id ?? '',
      title: s.title ?? '',
      audioUrl: s.audioUrl ?? '',
      coverImage: s.coverImage ?? '',
      artists: artistsStr,
    );
  }

  /// Factory for Trending song
  factory NowPlayingSong.fromTrendingModel(trandingModel.SongData s) {
    final artistsStr = (s.artists != null && s.artists.isNotEmpty)
        ? s.artists.map((a) => a.artistName ?? '').join(', ')
        : 'Unknown Artist';

    return NowPlayingSong(
      id: s.songId ?? '',
      title: s.title ?? '',
      audioUrl: s.audioUrl ?? '',
      coverImage: s.coverImage ?? '',
      artists: artistsStr,
    );
  }

  /// Factory for Mixed Song
  factory NowPlayingSong.fromMixedSong(mixedModel.Song s) {
    final artistsStr = s.artists.map((a) => a.artistName).join(', ');
    return NowPlayingSong(
      id: s.id,
      title: s.title,
      audioUrl: s.audioUrl ?? '',
      coverImage: s.coverImage ?? '',
      artists: artistsStr,
    );
  }

  /// Factory for User Playlist Song
  factory NowPlayingSong.fromUserPlaylist(userPlaylistModel.UserSong s) {
    debugPrint('Converting UserSong to NowPlayingSong:');
    debugPrint('  ID: ${s.id}');
    debugPrint('  Title: ${s.title}');
    debugPrint('  AudioURL: ${s.audioUrl}');

    // Validate audio URL
    if (s.audioUrl == null || s.audioUrl!.isEmpty) {
      debugPrint('  ERROR: Audio URL is null or empty!');
      throw Exception('Invalid audio URL for song: ${s.title}');
    }

    // Handle artists list
    final artistsStr = (s.artists != null && s.artists.isNotEmpty)
        ? s.artists.join(', ')
        : 'Unknown Artist';

    return NowPlayingSong(
      id: s.id ?? '',
      title: s.title ?? 'Unknown',
      audioUrl: s.audioUrl!,
      coverImage: s.coverImage ?? '',
      artists: artistsStr,
    );
  }

  /// Factory for Following Artist Song
  factory NowPlayingSong.fromuserPlaylist(userfollowingModel.Song s) {
    // Handle null checks for artists list
    final artistsStr = (s.artists != null && s.artists!.isNotEmpty)
        ? s.artists!.map((a) => a.artistname ?? 'Unknown').join(', ')
        : 'Unknown Artist';

    // Validate audio URL
    if (s.audioUrl == null || s.audioUrl!.isEmpty) {
      throw Exception('Invalid audio URL for song: ${s.title}');
    }

    return NowPlayingSong(
      id: s.id ?? '',
      title: s.title ?? 'Unknown',
      audioUrl: s.audioUrl!,
      coverImage: s.coverImage ?? '',
      artists: artistsStr,
    );
  }

  /// Factory for Search Result Song
  factory NowPlayingSong.fromSearchModel(searchModel.SearchSong s) {
    debugPrint('Converting SearchSong to NowPlayingSong:');
    debugPrint('  ID: ${s.id}');
    debugPrint('  Title: ${s.title}');
    debugPrint('  AudioURL: ${s.fileUrl}');

    // Validate audio URL
    if (s.fileUrl.isEmpty) {
      debugPrint('  ERROR: Audio URL is empty!');
      throw Exception('Invalid audio URL for song: ${s.title}');
    }

    // Handle artists list - safely extract artist names
    final artistsStr = (s.artists.isNotEmpty)
        ? s.artists
        .map((a) => a.artistname)
        .where((n) => n.isNotEmpty)
        .join(', ')
        : 'Unknown Artist';

    debugPrint('  Artists: $artistsStr');

    return NowPlayingSong(
      id: s.id,
      title: s.title,
      audioUrl: s.fileUrl,
      coverImage: s.coverImage,
      artists: artistsStr,
    );
  }

  /// Universal converter: Detects type at runtime
  static NowPlayingSong fromAny(dynamic s) {
    if (s is allSongModel.Song) {
      return NowPlayingSong.fromAllModel(s);
    }
    if (s is albumModel.Song) {
      return NowPlayingSong.fromAlbumModel(s);
    }
    if (s is artistModel.Song) {
      return NowPlayingSong.fromArtistModel(s);
    }
    if (s is favSongModel.Song) {
      return NowPlayingSong.fromFavModel(s);
    }
    if (s is tagModel.SongData) {
      return NowPlayingSong.fromTagModel(s);
    }
    if (s is trandingModel.SongData) {
      return NowPlayingSong.fromTrendingModel(s);
    }
    if (s is mixedModel.Song) {
      return NowPlayingSong.fromMixedSong(s);
    }
    if (s is userfollowingModel.Song) {
      return NowPlayingSong.fromuserPlaylist(s);
    }
    if (s is userPlaylistModel.UserSong) {
      return NowPlayingSong.fromUserPlaylist(s);
    }
    if (s is searchModel.SearchSong) {
      return NowPlayingSong.fromSearchModel(s);
    }
    throw Exception('Unsupported song type in fromAny: ${s.runtimeType}');
  }
}