import 'package:flutter/material.dart';
import '../viewModels/extra_challenge_models.dart';
import 'extra_challenge_category_row.dart';

class ExtraChallengesSection extends StatelessWidget {
  final List<ExtraChallengeCategory> categories;
  final Function(String id) onClickOpen;

  const ExtraChallengesSection({
    super.key,
    required this.categories,
    required this.onClickOpen,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final category in categories)
          ExtraChallengeCategoryRow(
            title: category.title,
            items: category.items,
            onClickOpen: onClickOpen,
          )
      ],
    );
  }
}
