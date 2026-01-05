class User {
  final String id;
  final String email;
  final String username;
  final int totalPoints;
  final int streak;


  User({
    required this.id,
    required this.email,
    required this.username,
    required this.totalPoints,
    required this.streak,
  });

  // Parse JSON to User
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      email: json['email'],
      username: json['username'],
      totalPoints: json['total_points'] ?? 0,
      streak: json['streak'] ?? 0,
    );
  }

  // Convert User to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'username': username,
      'total_points': totalPoints,
      'streak': streak,
    };
  }

  User copyWith({
    String? id,
    String? email,
    String? username,
    int? totalPoints,
    int? streak,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      username: username ?? this.username,
      totalPoints: totalPoints ?? this.totalPoints,
      streak: streak ?? this.streak,
    );
  }
}
