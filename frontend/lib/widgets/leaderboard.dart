import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../models/leaderboard_user.dart';
import '../styles/colors.dart';

class Leaderboard extends StatelessWidget {
  final List<LeaderboardUser> users;
  final String currentUserId;
  final Function(String) onSortChange;
  final String currentSort;

  const Leaderboard({
    super.key,
    required this.users,
    required this.currentUserId,
    required this.onSortChange,
    required this.currentSort,
  });

  Widget buildMedalIcon(int index) {
    String asset;

    switch (index) {
      case 0:
        asset = 'assets/icons/gold.svg';
        break;
      case 1:
        asset = 'assets/icons/silver.svg';
        break;
      case 2:
        asset = 'assets/icons/bronze.svg';
        break;
      default:
        // For rank > 3, we usually show the number.
        // But the design shows medals for top 3.
        return const SizedBox(width: 24); // Placeholder
    }

    // Use try-catch or safe builder if assets might be missing?
    // Assuming assets exist as per previous code.
    return SvgPicture.asset(
      asset,
      width: 24,
      height: 24,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Leaderboard',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
              ),
              GestureDetector(
                onTap: () {
                  final newSort = currentSort == 'total_points' ? 'streak' : 'total_points';
                  onSortChange(newSort);
                },
                child: const Text(
                  'Toggle by points/streak',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),

        // List
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: users.length,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemBuilder: (context, index) {
            final user = users[index];
            final isCurrentUser = user.id == currentUserId;
            final rank = index + 1;

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: isCurrentUser ? appColors.darkBlue : Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  if (!isCurrentUser)
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 5,
                      offset: const Offset(0, 2),
                    ),
                ],
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundImage: const AssetImage('assets/images/img.png'), // Placeholder
                  // child: Text(user.username[0].toUpperCase()),
                  radius: 20,
                ),
                title: Text(
                  user.username,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isCurrentUser ? Colors.white : Colors.black,
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (index < 3) buildMedalIcon(index),
                    if (index >= 3)
                       Text(
                        '${rank}th', // Basic ordinal suffix logic needed? using "th" for simplicity
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isCurrentUser ? Colors.white : Colors.black,
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
