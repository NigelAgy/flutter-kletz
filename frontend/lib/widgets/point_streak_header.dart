import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewModels/user_state.dart'; // adjust import to your project

class PointsStreakHeader extends StatelessWidget {
  final bool showUserInfo;

  const PointsStreakHeader({Key? key, this.showUserInfo = false}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Listen to UserState
    final userState = context.watch<UserState>();
    final user = userState.user;

    // If user is null, show default 0 values
    final points = user?.totalPoints ?? 0;
    final streak = user?.streak ?? 0;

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
        crossAxisAlignment: CrossAxisAlignment.center, // Align center vertically
        children: [

          /// POINTS (left)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TweenAnimationBuilder<int>(
                tween: IntTween(begin: 0, end: points),
                duration: const Duration(seconds: 1),
                curve: Curves.easeOutExpo,
                builder: (context, value, child) {
                  return Text(
                    value.toString(),
                    style: TextStyle(
                      fontSize: numberSize,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                },
              ),
              Text(
                "Points",
                style: TextStyle(fontSize: labelSize),
              ),
            ],
          ),

          /// USER AVATAR (Center, only if showUserInfo is true)
          if (showUserInfo && user != null)
            Column(
              children: [
                 Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.pinkAccent.withValues(alpha: 0.3),
                  ),
                  padding: const EdgeInsets.all(4), // Outer ring thickness
                  child: CircleAvatar(
                    radius: 35,
                    backgroundImage: const AssetImage('assets/images/img.png'), // Placeholder
                    backgroundColor: Colors.grey.shade200,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  user.username,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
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
                  TweenAnimationBuilder<int>(
                    tween: IntTween(begin: 0, end: streak),
                    duration: const Duration(seconds: 1),
                    curve: Curves.easeOutExpo,
                    builder: (context, value, child) {
                      return Text(
                        value.toString(),
                        style: TextStyle(
                          fontSize: numberSize,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    },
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
