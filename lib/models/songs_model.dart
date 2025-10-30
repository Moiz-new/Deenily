
class Song {
  final String id;
  final String title;
  final String coverImage;
  final String audioUrl;
  final String artists;
  final List<String> tags;
  final int views;
  final DateTime createdAt;

  Song({
    required this.id,
    required this.title,
    required this.coverImage,
    required this.audioUrl,
    required this.artists,
    required this.tags,
    required this.views,
    required this.createdAt,
  });

  factory Song.fromJson(Map<String, dynamic> json) {
    String artistsStr = '';
    if (json['artists'] != null && json['artists'] is List) {
      final artistList = json['artists'] as List;
      artistsStr = artistList
          .map((a) => a['artistname']?.toString() ?? '')
          .where((name) => name.isNotEmpty)
          .join(', ');
    }

    return Song(
      id: json['_id'] ?? '',
      title: json['title'] ?? '',
      coverImage: json['coverImage'] ?? '',
      audioUrl: json['audioUrl'] ?? '',
      artists: artistsStr,
      tags: (json['tags'] as List?)?.map((e) => e.toString()).toList() ?? [],
      views: json['views'] ?? 0,
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
    );
  }
}
