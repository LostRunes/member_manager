
class Profile {
  final String id;
  final String? fullName;
  final String? email;
  final String domain;
  final String role;
  final String rank;
  final DateTime? joinedAt;
  final String? avatarUrl;

  Profile({
    required this.id,
    this.fullName,
    this.email,
    required this.domain,
    required this.role,
    required this.rank,
    this.joinedAt,
    this.avatarUrl,
  });

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: json['id'] as String,
      fullName: json['full_name'] as String?,
      email: json['email'] as String?,
      domain: json['domain'] as String? ?? 'Management',
      role: json['role'] as String? ?? 'researcher',
      rank: json['rank'] as String? ?? 'Administrator',
      joinedAt: json['joined_at'] != null ? DateTime.parse(json['joined_at'] as String) : null,
      avatarUrl: json['avatar_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      'domain': domain,
      'role': role,
      'rank': rank,
      'joined_at': joinedAt?.toIso8601String(),
      'avatar_url': avatarUrl,
    };
  }
}
