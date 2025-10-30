import 'dart:convert';

/// Root Response
class UserFollowingResponse {
  final bool success;
  final int totalFollowing;
  final List<FollowingArtist> following;

  UserFollowingResponse({
    required this.success,
    required this.totalFollowing,
    required this.following,
  });

  factory UserFollowingResponse.fromJson(Map<String, dynamic> json) {
    return UserFollowingResponse(
      success: json['success'] ?? false,
      totalFollowing: json['totalFollowing'] ?? 0,
      following: (json['following'] as List<dynamic>?)
          ?.map((e) => FollowingArtist.fromJson(e))
          .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "success": success,
      "totalFollowing": totalFollowing,
      "following": following.map((e) => e.toJson()).toList(),
    };
  }

  static UserFollowingResponse fromRawJson(String str) =>
      UserFollowingResponse.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());
}

/// Artist in Following List
class FollowingArtist {
  final String id;
  final String artistname;
  final String? bio;
  final List<String> tags;
  final String? profileImage;
  final List<Song> songs;
  final List<dynamic> albums;
  final List<String> followers;
  final bool isVerified;
  final SocialLinks? socialLinks;
  final String createdAt;

  FollowingArtist({
    required this.id,
    required this.artistname,
    this.bio,
    required this.tags,
    this.profileImage,
    required this.songs,
    required this.albums,
    required this.followers,
    required this.isVerified,
    this.socialLinks,
    required this.createdAt,
  });

  factory FollowingArtist.fromJson(Map<String, dynamic> json) {
    return FollowingArtist(
      id: json['_id'] ?? "",
      artistname: json['artistname'] ?? "",
      bio: json['bio'],
      tags: List<String>.from(json['tags'] ?? []),
      profileImage: json['profileImage'],
      songs: (json['songs'] as List<dynamic>?)
          ?.map((e) => Song.fromJson(e))
          .toList() ??
          [],
      albums: json['albums'] ?? [],
      followers: List<String>.from(json['followers'] ?? []),
      isVerified: json['isVerified'] ?? false,
      socialLinks: json['socialLinks'] != null
          ? SocialLinks.fromJson(json['socialLinks'])
          : null,
      createdAt: json['createdAt'] ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "_id": id,
      "artistname": artistname,
      "bio": bio,
      "tags": tags,
      "profileImage": profileImage,
      "songs": songs.map((e) => e.toJson()).toList(),
      "albums": albums,
      "followers": followers,
      "isVerified": isVerified,
      "socialLinks": socialLinks?.toJson(),
      "createdAt": createdAt,
    };
  }
}

/// Song Model
class Song {
  final String id;
  final String title;
  final List<SongArtist> artists;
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
      id: json['_id'] ?? "",
      title: json['title'] ?? "",
      artists: (json['artists'] as List<dynamic>?)
          ?.map((e) => SongArtist.fromJson(e))
          .toList() ??
          [],
      coverImage: json['coverImage'],
      audioUrl: json['audioUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "_id": id,
      "title": title,
      "artists": artists.map((e) => e.toJson()).toList(),
      "coverImage": coverImage,
      "audioUrl": audioUrl,
    };
  }
}

/// Artist inside Song
class SongArtist {
  final String id;
  final String artistname;
  final String? profileImage;

  SongArtist({
    required this.id,
    required this.artistname,
    this.profileImage,
  });

  factory SongArtist.fromJson(Map<String, dynamic> json) {
    return SongArtist(
      id: json['_id'] ?? "",
      artistname: json['artistname'] ?? "",
      profileImage: json['profileImage'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "_id": id,
      "artistname": artistname,
      "profileImage": profileImage,
    };
  }
}

/// Social Links Model
class SocialLinks {
  final String? instagram;
  final String? twitter;
  final String? facebook;
  final String? youtube;
  final String? spotify;

  SocialLinks({
    this.instagram,
    this.twitter,
    this.facebook,
    this.youtube,
    this.spotify,
  });

  factory SocialLinks.fromJson(Map<String, dynamic> json) {
    return SocialLinks(
      instagram: json['instagram'],
      twitter: json['twitter'],
      facebook: json['facebook'],
      youtube: json['youtube'],
      spotify: json['spotify'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "instagram": instagram,
      "twitter": twitter,
      "facebook": facebook,
      "youtube": youtube,
      "spotify": spotify,
    };
  }
}
