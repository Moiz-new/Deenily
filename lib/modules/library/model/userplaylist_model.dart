class UserPlaylist {
  final String id;
  final String name;
  final String createdBy;
  final String createdAt;

  UserPlaylist({
    required this.id,
    required this.name,
    required this.createdBy,
    required this.createdAt,
  });

  factory UserPlaylist.fromJson(Map<String, dynamic> json) {
    return UserPlaylist(
      id: json['_id'] as String,
      name: json['name'] as String,
      createdBy: json['createdBy'] as String? ?? '',
      createdAt: json['createdAt'] as String? ?? '',
    );
  }
}
