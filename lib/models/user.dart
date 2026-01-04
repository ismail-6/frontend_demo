class User {
  final int id;
  final String userId;
  final String username;
  final DateTime createdAt;

  User({
    required this.id,
    required this.userId,
    required this.username,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      userId: json['user_id'] as String,
      username: json['username'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'username': username,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
