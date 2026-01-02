class LeaderboardUser {
  final String id;
  final String username;
  final int totalPoints;

  LeaderboardUser({
    required this.id,
    required this.username,
    required this.totalPoints,
  });

  factory LeaderboardUser.fromJson(Map<String, dynamic> json) {
    return LeaderboardUser(
      id: json['id'],
      username: json['username'],
      totalPoints: json['total_points'],
    );
  }
}
