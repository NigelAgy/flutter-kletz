import 'package:flutter/material.dart';
import 'extra_challenge_item.dart';
import '../viewModels/extra_challenge_models.dart';

class ExtraChallengeCategoryRow extends StatelessWidget {
  final String title;
  final List<ExtraChallengeItemModel> items;
  final Function(ExtraChallengeItemModel item) onClickOpen;

  const ExtraChallengeCategoryRow({
    super.key,
    required this.title,
    required this.items,
    required this.onClickOpen,
  });

  IconData _getCategoryIcon() {
    switch (title.toLowerCase()) {
      case 'inner circle':
        return Icons.favorite_rounded;
      case 'outer circle':
        return Icons.group_rounded;
      case 'strangers':
        return Icons.public_rounded;
      default:
        return Icons.star_rounded;
    }
  }

  Color _getCategoryColor() {
    switch (title.toLowerCase()) {
      case 'inner circle':
        return const Color(0xFFE91E63); // Pink
      case 'outer circle':
        return const Color(0xFF2196F3); // Blue
      case 'strangers':
        return const Color(0xFF9C27B0); // Purple
      default:
        return const Color(0xFF607D8B); // Blue grey
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryColor = _getCategoryColor();

    return Container(
      margin: const EdgeInsets.only(bottom: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: categoryColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _getCategoryIcon(),
                    size: 20,
                    color: categoryColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _formatTitle(title),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A1A2E),
                          letterSpacing: -0.3,
                        ),
                      ),
                      Text(
                        '${items.length} challenges',
                        style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                // Progress indicator
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: categoryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${items.where((i) => i.isCompleted).length}/${items.length}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: categoryColor,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Horizontal scroll list
          SizedBox(
            height: 90,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: items.length,
              itemBuilder: (_, i) {
                final item = items[i];
                return ExtraChallengeItem(item: item, onClickOpen: onClickOpen);
              },
            ),
          ),
        ],
      ),
    );
  }

  String _formatTitle(String title) {
    return title
        .split(' ')
        .map((word) {
          if (word.isEmpty) return word;
          return word[0].toUpperCase() + word.substring(1).toLowerCase();
        })
        .join(' ');
  }
}

