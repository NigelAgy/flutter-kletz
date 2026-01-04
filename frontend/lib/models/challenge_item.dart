class ChallengeItem {
  String id;
  String title;
  String description;
  int points;
  String difficulty;
  String category;
  bool isCompleted;
  DateTime? deadline;

  ChallengeItem(
    this.id,
    this.title,
    this.description,
    this.points,
    this.difficulty,
    this.category,
    this.isCompleted, {
    this.deadline,
  });

  // Toggle completion
  void setIsCompleted() {
    isCompleted = !isCompleted;
  }

  // Create from JSON
  factory ChallengeItem.fromJson(Map<String, dynamic> json) {
    return ChallengeItem(
      // Backend returns 'userChallengeId' but we use 'id' in the model
      (json['userChallengeId'] ?? json['id'] ?? '').toString(),
      (json['title'] ?? '').toString(),
      (json['description'] ?? '').toString(),
      (json['points'] is int)
          ? json['points'] as int
          : (json['points'] is num)
          ? (json['points'] as num).toInt()
          : 0,
      (json['difficulty'] ?? '').toString(),
      (json['category'] ?? '').toString(),
      json['completed'] ??
          json['isCompleted'] ??
          false, // Backend returns 'completed'
      deadline: json['deadline'] != null ? DateTime.parse(json['deadline']) : null,
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'points': points,
      'difficulty': difficulty,
      'category': category,
      'isCompleted': isCompleted,
    };
  }

  @override
  String toString() {
    return 'WeeklyChallengeItem(id: $id, title: "$title", isCompleted: $isCompleted)';
  }
}
