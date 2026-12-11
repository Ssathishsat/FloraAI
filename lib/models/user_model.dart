class UserModel {
  final String id;
  final String email;
  final String name;
  final String? avatarUrl;
  final String language;
  final bool notificationsEnabled;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const UserModel({
    required this.id,
    required this.email,
    required this.name,
    this.avatarUrl,
    this.language = 'en',
    this.notificationsEnabled = false,
    this.createdAt,
    this.updatedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as String,
        email: json['email'] as String,
        name: json['name'] as String,
        avatarUrl: json['avatar_url'] as String?,
        language: (json['language'] as String?) ?? 'en',
        createdAt: json['created_at'] != null
            ? DateTime.tryParse(json['created_at'] as String)
            : null,
        updatedAt: json['updated_at'] != null
            ? DateTime.tryParse(json['updated_at'] as String)
            : null,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'name': name,
        'avatar_url': avatarUrl,
        'language': language,
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
      };

  UserModel copyWith({
    String? id, String? email, String? name,
    String? avatarUrl, String? language,
    bool? notificationsEnabled,
    DateTime? createdAt, DateTime? updatedAt,
  }) => UserModel(
        id: id ?? this.id, email: email ?? this.email, name: name ?? this.name,
        avatarUrl: avatarUrl ?? this.avatarUrl, language: language ?? this.language,
        notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
        createdAt: createdAt ?? this.createdAt, updatedAt: updatedAt ?? this.updatedAt);
}
