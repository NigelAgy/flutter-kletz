import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewModels/user_state.dart'; // adjust import to your project

class PointsStreakHeader extends StatelessWidget {
  const PointsStreakHeader({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Listen to UserState
    final userState = context.watch<UserState>();
    final user = userState.user;

    // If user is null, show default 0 values
    final points = user?.totalPoints ?? 0;
    final streak =  0; // assuming you have a streak field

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
