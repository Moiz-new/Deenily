class AdModel {
  final String id;
  final String title;
  final String? audio;
  final String? video;
  final String coverImage;
  final String affiliateLink;
  final int duration;
  final bool active;
  final int views;
  final int clicks;
  final DateTime createdAt;

  AdModel({
    required this.id,
    required this.title,
    this.audio,
    this.video,
    required this.coverImage,
    required this.affiliateLink,
    required this.duration,
    required this.active,
    required this.views,
    required this.clicks,
    required this.createdAt,
  });

  factory AdModel.fromJson(Map<String, dynamic> json) {
    return AdModel(
      id: json['_id'] ?? '',
      title: json['title'] ?? '',
      audio: json['audio'],
      video: json['video'],
      coverImage: json['coverImage'] ?? '',
      affiliateLink: json['affiliateLink'] ?? '',
      duration: json['duration'] ?? 0,
      active: json['active'] ?? false,
      views: json['views'] ?? 0,
      clicks: json['clicks'] ?? 0,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }

  bool get hasVideo => video != null && video!.isNotEmpty;
  bool get hasAudio => audio != null && audio!.isNotEmpty;
}