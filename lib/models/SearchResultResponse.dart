// searchresult_model.dart

class SearchResultResponse {
  final bool success;
  final String language;
  final int total;
  final int returned;
  final int limit;
  final List<SearchSong> songs;

  SearchResultResponse({
    required this.success,
    required this.language,
    required this.total,
    required this.returned,
    required this.limit,
    required this.songs,
  });

  factory SearchResultResponse.fromJson(Map<String, dynamic> json) {
    return SearchResultResponse(
      success: json['success'] ?? false,
      language: json['language'] ?? 'en',
      total: json['total'] ?? 0,
      returned: json['returned'] ?? 0,
      limit: json['limit'] ?? 20,
      songs: (json['songs'] as List<dynamic>?)
          ?.map((song) => SearchSong.fromJson(song))
          .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'language': language,
      'total': total,
      'returned': returned,
      'limit': limit,
      'songs': songs.map((song) => song.toJson()).toList(),
    };
  }
}

class SearchSong {
  final String id;
  final String title;
  final List<SearchArtist> artists;
  final List<SearchArtist> featuringArtists;
  final List<String> genre;
  final String language;
  final List<String> instrumentalists;
  final String coverImage;
  final String fileUrl; // This is audioUrl in API
  final String lyrics;
  final List<SearchTag> tags;
  final List<dynamic> moodTags;
  final int bpm;
  final bool withMusic;
  final List<String> genderVoice;
  final String? eraStyle;
  final String? ageTag;
  final dynamic audienceTag;
  final String? duration;
  final bool? isFavorite;

  SearchSong({
    required this.id,
    required this.title,
    required this.artists,
    required this.featuringArtists,
    required this.genre,
    required this.language,
    required this.instrumentalists,
    required this.coverImage,
    required this.fileUrl,
    required this.lyrics,
    required this.tags,
    required this.moodTags,
    required this.bpm,
    required this.withMusic,
    required this.genderVoice,
    this.eraStyle,
    this.ageTag,
    this.audienceTag,
    this.duration,
    this.isFavorite,
  });

  factory SearchSong.fromJson(Map<String, dynamic> json) {
    return SearchSong(
      id: json['_id'] ?? '',
      title: json['title'] ?? 'Unknown Title',
      artists: (json['artists'] as List<dynamic>?)
          ?.map((artist) => SearchArtist.fromJson(artist))
          .toList() ??
          [],
      featuringArtists: (json['featuringArtists'] as List<dynamic>?)
          ?.map((artist) => SearchArtist.fromJson(artist))
          .toList() ??
          [],
      genre: (json['genre'] as List<dynamic>?)
          ?.map((g) => g.toString())
          .toList() ??
          [],
      language: json['language'] ?? 'unknown',
      instrumentalists: (json['instrumentalists'] as List<dynamic>?)
          ?.map((i) => i.toString())
          .toList() ??
          [],
      coverImage: json['coverImage'] ?? '',
      fileUrl: json['audioUrl'] ?? '', // Map audioUrl to fileUrl
      lyrics: json['lyrics'] ?? '',
      tags: (json['tags'] as List<dynamic>?)
          ?.map((tag) => SearchTag.fromJson(tag))
          .toList() ??
          [],
      moodTags: json['moodTags'] ?? [],
      bpm: json['bpm'] ?? 0,
      withMusic: json['withMusic'] ?? false,
      genderVoice: (json['genderVoice'] as List<dynamic>?)
          ?.map((g) => g.toString())
          .toList() ??
          [],
      eraStyle: json['eraStyle'],
      ageTag: json['ageTag'],
      audienceTag: json['audienceTag'],
      duration: json['duration'],
      isFavorite: json['isFavorite'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'title': title,
      'artists': artists.map((a) => a.toJson()).toList(),
      'featuringArtists': featuringArtists.map((a) => a.toJson()).toList(),
      'genre': genre,
      'language': language,
      'instrumentalists': instrumentalists,
      'coverImage': coverImage,
      'audioUrl': fileUrl,
      'lyrics': lyrics,
      'tags': tags.map((t) => t.toJson()).toList(),
      'moodTags': moodTags,
      'bpm': bpm,
      'withMusic': withMusic,
      'genderVoice': genderVoice,
      'eraStyle': eraStyle,
      'ageTag': ageTag,
      'audienceTag': audienceTag,
      'duration': duration,
      'isFavorite': isFavorite,
    };
  }
}

class SearchArtist {
  final String id;
  final String artistname;
  final String? bio;
  final List<SearchTag>? tags;
  final String? profileImage;
  final List<dynamic>? albums;
  final List<dynamic>? followers;
  final bool? isVerified;
  final String? createdAt;

  SearchArtist({
    required this.id,
    required this.artistname,
    this.bio,
    this.tags,
    this.profileImage,
    this.albums,
    this.followers,
    this.isVerified,
    this.createdAt,
  });

  factory SearchArtist.fromJson(Map<String, dynamic> json) {
    return SearchArtist(
      id: json['_id'] ?? '',
      artistname: json['artistname'] ?? 'Unknown Artist',
      bio: json['bio'],
      tags: (json['tags'] as List<dynamic>?)
          ?.map((tag) => SearchTag.fromJson(tag))
          .toList(),
      profileImage: json['profileImage'],
      albums: json['albums'],
      followers: json['followers'],
      isVerified: json['isVerified'],
      createdAt: json['createdAt'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'artistname': artistname,
      'bio': bio,
      'tags': tags?.map((t) => t.toJson()).toList(),
      'profileImage': profileImage,
      'albums': albums,
      'followers': followers,
      'isVerified': isVerified,
      'createdAt': createdAt,
    };
  }
}

class SearchTag {
  final String id;
  final String display;

  SearchTag({
    required this.id,
    required this.display,
  });

  factory SearchTag.fromJson(Map<String, dynamic> json) {
    return SearchTag(
      id: json['_id'] ?? '',
      display: json['display'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'display': display,
    };
  }
}