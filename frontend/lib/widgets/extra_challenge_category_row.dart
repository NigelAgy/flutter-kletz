import 'package:flutter/material.dart';
import 'extra_challenge_item.dart';
import '../viewModels/extra_challenge_models.dart';

class ExtraChallengeCategoryRow extends StatelessWidget {
  final String title;
  final List<ExtraChallengeItemModel> items;
  final Function(String id) onClickOpen;

  const ExtraChallengeCategoryRow({
    super.key,
    required this.title,
    required this.items,
    required this.onClickOpen,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 350,
      margin: EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Text(
              title,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),

          const SizedBox(height: 12),

          // Scroll row
          SizedBox(
            height: 90,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              itemBuilder: (_, i) {
                final item = items[i];
                return ExtraChallengeItem(
                  id: item.id,
                  index: item.index,
                  isCompleted: item.isCompleted,
                  onClickOpen: onClickOpen,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
