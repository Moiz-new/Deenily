
class AdModel {
  final String id;
  final String title;
  final String type;
  final String mediaUrl;
  final String affiliateLink;
  final int duration;
  final bool active;
  final DateTime createdAt;

  AdModel({
    required this.id,
    required this.title,
    required this.type,
    required this.mediaUrl,
    required this.affiliateLink,
    required this.duration,
    required this.active,
    required this.createdAt,
  });

  factory AdModel.fromJson(Map<String, dynamic> json) {
    final ad = json['ad'];
    return AdModel(
      id: ad['_id'] ?? '',
      title: ad['title'] ?? '',
      type: ad['type'] ?? '',
      mediaUrl: ad['video'] ?? '', // same key for video/audio/image
      affiliateLink: ad['affiliateLink'] ?? '',
      duration: ad['duration'] ?? 0,
      active: ad['active'] ?? false,
      createdAt: DateTime.tryParse(ad['createdAt'] ?? '') ?? DateTime.now(),
    );
  }
}
