import 'package:flutter/material.dart';
import '../viewModels/extra_challenge_models.dart';

class ExtraChallengeItem extends StatelessWidget {
  final ExtraChallengeItemModel item;
  final Function(ExtraChallengeItemModel item) onClickOpen;

  const ExtraChallengeItem({
    super.key,
    required this.item,
    required this.onClickOpen,
  });

  Color _getDifficultyColor() {
    switch (item.difficulty.toLowerCase()) {
      case 'easy':
        return const Color(0xFF4CAF50); // Green
      case 'medium':
        return const Color(0xFFFF9800); // Orange
      case 'hard':
        return const Color(0xFFE53935); // Red
      default:
        return const Color(0xFF9E9E9E); // Grey
    }
  }

  Color _getBackgroundColor() {
    if (item.isCompleted) {
      return Colors.grey[200]!;
    }
    switch (item.difficulty.toLowerCase()) {
      case 'easy':
        return const Color(0xFFE8F5E9); // Light green
      case 'medium':
        return const Color(0xFFFFF3E0); // Light orange
      case 'hard':
        return const Color(0xFFFFEBEE); // Light red
      default:
        return const Color(0xFFF5F5F5);
    }
  }

  @override
  Widget build(BuildContext context) {
    final difficultyColor = _getDifficultyColor();
    final backgroundColor = _getBackgroundColor();

    return GestureDetector(
      onTap: item.isCompleted ? null : () => onClickOpen(item),
      child: Container(
        width: 80,
        height: 80,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: item.isCompleted
                ? Colors.grey[400]!
                : difficultyColor.withValues(alpha: 0.3),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: item.isCompleted
              ? Icon(Icons.check_rounded, size: 32, color: Colors.grey[600])
              : Text(
                  item.index.toString(),
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: difficultyColor,
                  ),
                ),
        ),
      ),
    );
  }
}

