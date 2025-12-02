class User {
  final String id;
  final String email;
  final String username;
  final int totalPoints;


  User({
    required this.id,
    required this.email,
    required this.username,
    required this.totalPoints,
  });

  // Parse JSON to User
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      email: json['email'],
      username: json['username'],
      totalPoints: json['total_points'] ?? 0,
    );
  }

  // Convert User to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'username': username,
      'total_points': totalPoints,
    };
  }
}
