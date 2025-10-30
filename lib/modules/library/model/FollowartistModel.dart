class FollowingArtistModel {
  final String id;
  final String artistName;
  final String? profileImage;
  final List<ArtistSong> songs;

  FollowingArtistModel({
    required this.id,
    required this.artistName,
    this.profileImage,
    required this.songs,
  });

  factory FollowingArtistModel.fromJson(Map<String, dynamic> json) {
    return FollowingArtistModel(
      id: json['_id'] ?? '',
      artistName: json['artistname'] ?? 'Unknown Artist',
      profileImage: json['profileImage'],
      songs: (json['songs'] as List<dynamic>?)
          ?.map((song) => ArtistSong.fromJson(song))
          .toList() ??
          [],
    );
  }
}

class ArtistSong {
  final String id;
  final String title;
  final String audioUrl;
  final String? coverImage;
  final List<SongArtist> artists;

  ArtistSong({
    required this.id,
    required this.title,
    required this.audioUrl,
    this.coverImage,
    required this.artists,
  });

  factory ArtistSong.fromJson(Map<String, dynamic> json) {
    return ArtistSong(
      id: json['_id'] ?? '',
      title: json['title'] ?? 'Unknown Title',
      audioUrl: json['audioUrl'] ?? '',
      coverImage: json['coverImage'],
      artists: (json['artists'] as List<dynamic>?)
          ?.map((artist) => SongArtist.fromJson(artist))
          .toList() ??
          [],
    );
  }

  String get artistsNames {
    if (artists.isEmpty) return 'Unknown Artist';
    return artists.map((a) => a.artistName).join(', ');
  }
}

class SongArtist {
  final String id;
  final String artistName;
  final String? profileImage;

  SongArtist({
    required this.id,
    required this.artistName,
    this.profileImage,
  });

  factory SongArtist.fromJson(Map<String, dynamic> json) {
    return SongArtist(
      id: json['_id'] ?? '',
      artistName: json['artistname'] ?? 'Unknown Artist',
      profileImage: json['profileImage'],
    );
  }
}