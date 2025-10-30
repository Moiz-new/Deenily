// song_response_model.dart
class TrandingSongsModel {
  final bool success;
  final int count;
  final List<SongData> songs;

  TrandingSongsModel({
    required this.success,
    required this.count,
    required this.songs,
  });

  factory TrandingSongsModel.fromJson(Map<String, dynamic> json) {
    return TrandingSongsModel(
      success: json['success'] ?? false,
      count: json['count'] ?? 0,
      songs: json['songs'] != null
          ? List<SongData>.from(
          (json['songs'] as List).map((x) => SongData.fromJson(x)))
          : [],
    );
  }

  Map<String, dynamic> toJson() => {
    'success': success,
    'count': count,
    'songs': songs.map((x) => x.toJson()).toList(),
  };
}

class SongData {
  final String songId;
  final String title;
  final String coverImage;
  final String audioUrl;
  final List<ArtistData> artists;

  SongData({
    required this.songId,
    required this.title,
    required this.coverImage,
    required this.audioUrl,
    required this.artists,
  });

  factory SongData.fromJson(Map<String, dynamic> json) {
    return SongData(
      songId: json['_id'] ?? '',
      title: json['title'] ?? '',
      coverImage: json['coverImage'] ?? '',
      audioUrl: json['audioUrl'] ?? '',
      artists: json['artists'] != null
          ? List<ArtistData>.from(
          (json['artists'] as List).map((x) => ArtistData.fromJson(x)))
          : [],
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': songId,
    'title': title,
    'coverImage': coverImage,
    'audioUrl': audioUrl,
    'artists': artists.map((x) => x.toJson()).toList(),
  };
}

class ArtistData {
  final String artistId;
  final String artistName;

  ArtistData({
    required this.artistId,
    required this.artistName,
  });

  factory ArtistData.fromJson(Map<String, dynamic> json) {
    return ArtistData(
      artistId: json['_id'] ?? '',
      artistName: json['artistname'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': artistId,
    'artistName': artistName,
  };
}
