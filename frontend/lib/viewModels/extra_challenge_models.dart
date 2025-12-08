class ExtraChallengeCategory {
  final String title;
  final List<ExtraChallengeItemModel> items;

  ExtraChallengeCategory({required this.title, required this.items});
}

class ExtraChallengeItemModel {
  final String id;
  final int index;
  final bool isCompleted;

  ExtraChallengeItemModel({
    required this.id,
    required this.index,
    this.isCompleted = false,
  });
}
