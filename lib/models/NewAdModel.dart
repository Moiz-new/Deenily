class AdModel {
  final String id;
  final String title;
  final String? audio;
  final String? video;
  final String coverImage;
  final String affiliateLink;
  final int duration;
  final bool active;

  AdModel({
    required this.id,
    required this.title,
    this.audio,
    this.video,
    required this.coverImage,
    required this.affiliateLink,
    required this.duration,
    required this.active,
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
    );
  }

  bool get hasVideo => video != null && video!.isNotEmpty;
  bool get hasAudio => audio != null && audio!.isNotEmpty;
}