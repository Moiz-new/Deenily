class DashboardTagsModel {
  bool? success;
  List<TagData>? tags;

  DashboardTagsModel({this.success, this.tags});

  factory DashboardTagsModel.fromJson(Map<String, dynamic> json) {
    return DashboardTagsModel(
      success: json['success'],
      tags: (json['tags'] as List?)
          ?.map((e) => TagData.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'tags': tags?.map((e) => e.toJson()).toList(),
    };
  }
}

class TagData {
  String? tag;
  List<SongData>? songs;

  TagData({this.tag, this.songs});

  factory TagData.fromJson(Map<String, dynamic> json) {
    return TagData(
      tag: json['tagName'], // API returns 'tagName'
      songs: (json['songs'] as List?)
          ?.map((e) => SongData.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tagName': tag,
      'songs': songs?.map((e) => e.toJson()).toList(),
    };
  }
}

class SongData {
  String? id;
  String? title;
  List<ArtistData>? artists;
  List<String>? tags;
  String? coverImage;
  String? audioUrl;
  int? views;
  String? createdAt;
  String? description;

  SongData({
    this.id,
    this.title,
    this.artists,
    this.tags,
    this.coverImage,
    this.audioUrl,
    this.views,
    this.createdAt,
    this.description,
  });

  factory SongData.fromJson(Map<String, dynamic> json) {
    // Generate a unique ID if not provided
    final songId = json['_id'] ??
        json['id'] ??
        '${json['audioUrl']?.hashCode ?? DateTime.now().millisecondsSinceEpoch}';

    return SongData(
      id: songId.toString(),
      title: json['title'] ?? _extractTitleFromUrl(json['audioUrl']),
      artists: (json['artists'] as List?)
          ?.map((e) => ArtistData.fromJson(e))
          .toList() ?? [],
      tags: json['tags'] != null
          ? (json['tags'] as List).map((e) => e.toString()).toList()
          : [],
      coverImage: json['coverImage'] ?? json['image'], // API returns 'image'
      audioUrl: json['audioUrl'],
      views: json['views'] ?? 0,
      createdAt: json['createdAt'] ?? DateTime.now().toIso8601String(),
      description: json['description'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'title': title,
      'artists': artists?.map((e) => e.toJson()).toList(),
      'tags': tags,
      'coverImage': coverImage,
      'image': coverImage,
      'audioUrl': audioUrl,
      'views': views,
      'createdAt': createdAt,
      'description': description,
    };
  }

  // Helper method to extract title from audio URL
  static String _extractTitleFromUrl(String? url) {
    if (url == null || url.isEmpty) return 'Untitled';

    try {
      final fileName = url.split('/').last;
      final nameWithoutExt = fileName.split('.').first;
      // Remove hash/timestamp prefix if present
      final cleaned = nameWithoutExt.replaceFirst(RegExp(r'^\d+-'), '');
      return cleaned.replaceAll('-', ' ').replaceAll('_', ' ');
    } catch (e) {
      return 'Untitled';
    }
  }
}

class ArtistData {
  String? id;
  String? artistname;
  String? profileImage;

  ArtistData({this.id, this.artistname, this.profileImage});

  factory ArtistData.fromJson(Map<String, dynamic> json) {
    return ArtistData(
      id: json['_id'] ?? json['id'],
      artistname: json['artistname'] ?? json['artistName'] ?? 'Unknown Artist',
      profileImage: json['profileImage'] ?? json['image'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'artistname': artistname,
      'artistName': artistname,
      'profileImage': profileImage,
      'image': profileImage,
    };
  }
}