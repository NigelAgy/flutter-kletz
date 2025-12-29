import 'package:flutter/material.dart';

class RateThisChallenge extends StatelessWidget {
  final Function(int rating) onRate;

  const RateThisChallenge({
    super.key,
    required this.onRate,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "How did this challenge make you feel?",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 24),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _emojiButton(context, "👹", 1),
                _emojiButton(context, "🙂", 2),
                _emojiButton(context, "😃", 3),
                _emojiButton(context, "🤩", 4),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _emojiButton(BuildContext context, String emoji, int value) {
    return GestureDetector(
      onTap: () {
        onRate(value);
        Navigator.of(context).pop(); // stäng popup
      },
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: Colors.yellow[200],
          borderRadius: BorderRadius.circular(14),
        ),
        alignment: Alignment.center,
        child: Text(
          emoji,
          style: TextStyle(fontSize: 28),
        ),
      ),
    );
  }
}
