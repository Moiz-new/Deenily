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
      returned: json['returned'] ?? json['count'] ?? 0,
      limit: json['limit'] ?? 20,
      songs: (json['songs'] as List<dynamic>? ?? [])
          .map((song) => SearchSong.fromJson(song))
          .toList(),
    );
  }
}

// ======================================================
// FIXED MODEL (IMPORTANT PART)
// ======================================================

class SearchSong {
  final String id;
  final String title;
  final List<SearchArtist> artists;
  final List<SearchArtist> featuringArtists;
  final List<String> genre;
  final String language;
  final List<String> instrumentalists;
  final String coverImage;
  final String fileUrl;
  final String lyrics;
  final List<SearchTag> tags;
  final List<dynamic> moodTags;
  final int bpm;
  final bool withMusic;
  final List<String> genderVoice;

  final EraStyle? eraStyle;       // FIXED
  final AgeTag? ageTag;           // FIXED
  final AudienceTag? audienceTag; // FIXED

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

      artists: (json['artists'] as List<dynamic>? ?? [])
          .map((artist) => SearchArtist.fromJson(artist))
          .toList(),

      featuringArtists: (json['featuringArtists'] as List<dynamic>? ?? [])
          .map((artist) => SearchArtist.fromJson(artist))
          .toList(),

      genre: (json['genre'] as List<dynamic>? ?? [])
          .map((g) => g is Map ? g['display'].toString() : g.toString())
          .toList(),

      language: json['language'] ?? 'unknown',

      instrumentalists:
      (json['instrumentalists'] as List<dynamic>? ?? []).map((i) => i.toString()).toList(),

      coverImage: json['coverImage'] ?? '',
      fileUrl: json['audioUrl'] ?? '',

      lyrics: json['lyrics'] ?? '',

      tags: (json['tags'] as List<dynamic>? ?? [])
          .map((tag) => SearchTag.fromJson(tag))
          .toList(),

      moodTags: json['moodTags'] ?? [],
      bpm: json['bpm'] ?? 0,
      withMusic: json['withMusic'] ?? false,

      genderVoice:
      (json['genderVoice'] as List<dynamic>? ?? []).map((g) => g.toString()).toList(),

      eraStyle: json['eraStyle'] != null ? EraStyle.fromJson(json['eraStyle']) : null,
      ageTag: json['ageTag'] != null ? AgeTag.fromJson(json['ageTag']) : null,
      audienceTag:
      json['audienceTag'] != null ? AudienceTag.fromJson(json['audienceTag']) : null,

      duration: json['duration'],
      isFavorite: json['isFavorite'],
    );
  }
}

// ======================================================
// NEW MODEL CLASSES (REQUIRED)
// ======================================================

class EraStyle {
  final String? original;
  final Map<String, dynamic>? translations;

  EraStyle({this.original, this.translations});

  factory EraStyle.fromJson(Map<String, dynamic> json) {
    return EraStyle(
      original: json['original'],
      translations: json['translations'],
    );
  }
}

class AgeTag {
  final String? original;
  final Map<String, dynamic>? translations;

  AgeTag({this.original, this.translations});

  factory AgeTag.fromJson(Map<String, dynamic> json) {
    return AgeTag(
      original: json['original'],
      translations: json['translations'],
    );
  }
}

class AudienceTag {
  final String? original;
  final Map<String, dynamic>? translations;

  AudienceTag({this.original, this.translations});

  factory AudienceTag.fromJson(Map<String, dynamic> json) {
    return AudienceTag(
      original: json['original'],
      translations: json['translations'],
    );
  }
}

// ======================================================
// ARTIST MODEL
// ======================================================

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
      tags: (json['tags'] as List<dynamic>? ?? [])
          .map((tag) => SearchTag.fromJson(tag))
          .toList(),
      profileImage: json['profileImage'],
      albums: json['albums'],
      followers: json['followers'],
      isVerified: json['isVerified'],
      createdAt: json['createdAt'],
    );
  }
}

// ======================================================
// TAG MODEL
// ======================================================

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
}
