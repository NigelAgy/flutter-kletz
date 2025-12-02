class WeeklyChallengeItem {
  String id;
  String title;
  String description;
  int points;
  String difficulty;
  String category;
  bool isCompleted;

  WeeklyChallengeItem(
      this.id,
      this.title,
      this.description,
      this.points,
      this.difficulty,
      this.category,
      this.isCompleted,
      );

  // Toggle completion
  void setIsCompleted() {
    isCompleted = !isCompleted;
  }

  // Create from JSON
  factory WeeklyChallengeItem.fromJson(Map<String, dynamic> json) {
    return WeeklyChallengeItem(
      json['id'] as String,
      json['title'] as String,
      json['description'] as String,
      json['points'] as int,
      json['difficulty'] as String,
      json['category'] as String,
      false, // default isCompleted to false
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
