import 'package:flutter/material.dart';

class ExtraChallengeItem extends StatelessWidget {
  final String id;
  final int index;
  final bool isCompleted;
  final Function(String id) onClickOpen;

  const ExtraChallengeItem({
    super.key,
    required this.id,
    required this.index,
    required this.isCompleted,
    required this.onClickOpen,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isCompleted ? null : () => onClickOpen(id),
      child: Container(
        width: 80,
        height: 80,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: isCompleted ? Colors.grey[300] : Color(0xFFFFE083), // gul
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.black.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Center(
          child: isCompleted
              ? Icon(Icons.check, size: 30, color: Colors.black54)
              : Text(
            index.toString(),
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
