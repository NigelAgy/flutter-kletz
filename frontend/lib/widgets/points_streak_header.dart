import 'package:flutter/material.dart';

class PointsStreakHeader extends StatelessWidget {
  final int points;
  final int streak;

  const PointsStreakHeader({
    Key? key,
    required this.points,
    required this.streak,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    // Responsive scaling
    double numberSize = width < 350 ? 22 : 28;
    double labelSize = width < 350 ? 13 : 16;
    double iconSize = width < 350 ? 22 : 28;
    double horizontalPadding = width < 350 ? 16 : 24;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [

          /// POINTS (left)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                points.toString(),
                style: TextStyle(
                  fontSize: numberSize,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                "Points",
                style: TextStyle(fontSize: labelSize),
              ),
            ],
          ),

          /// STREAK (right)
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "🔥",
                    style: TextStyle(fontSize: iconSize),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    streak.toString(),
                    style: TextStyle(
                      fontSize: numberSize,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Text(
                "Streak",
                style: TextStyle(fontSize: labelSize),
              ),
            ],
          ),

        ],
      ),
    );
  }
}
