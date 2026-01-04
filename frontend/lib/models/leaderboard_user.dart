class LeaderboardUser {
  final String id;
  final String username;
  final int totalPoints;
  final int streak;

  LeaderboardUser({
    required this.id,
    required this.username,
    required this.totalPoints,
    required this.streak,
  });

  factory LeaderboardUser.fromJson(Map<String, dynamic> json) {
    return LeaderboardUser(
      id: json['id'],
      username: json['username'],
      totalPoints: json['total_points'] ?? 0,
      streak: json['streak'] ?? 0,
    );
  }
}
