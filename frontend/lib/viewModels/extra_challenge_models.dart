class ExtraChallengeCategory {
  final String title;
  final List<ExtraChallengeItemModel> items;

  ExtraChallengeCategory({required this.title, required this.items});
}

class ExtraChallengeItemModel {
  final String userChallengeId;
  final String challengeId;
  final String title;
  final String description;
  final int points;
  final String difficulty;
  final String category;
  final int index;
  final bool isCompleted;

  ExtraChallengeItemModel({
    required this.userChallengeId,
    required this.challengeId,
    required this.title,
    required this.description,
    required this.points,
    required this.difficulty,
    required this.category,
    required this.index,
    this.isCompleted = false,
  });

  factory ExtraChallengeItemModel.fromJson(
    Map<String, dynamic> json, {
    int index = 0,
  }) {
    return ExtraChallengeItemModel(
      userChallengeId: json['userChallengeId'],
      challengeId: json['challengeId'],
      title: json['title'],
      description: json['description'],
      points: json['points'] ?? 0,
      difficulty: json['difficulty'] ?? 'easy',
      category: json['category'],
      index: index,
      isCompleted: json['completed'] ?? false,
    );
  }
}

