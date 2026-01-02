import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../models/leaderboard_user.dart';

class Leaderboard extends StatelessWidget {
  final List<LeaderboardUser> users;

  const Leaderboard({super.key, required this.users});

  Widget buildMedalIcon(int rank) {
    String asset;

    switch (rank) {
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
        return Text('#${rank + 1}', style: TextStyle(fontSize: 20),);
    }

    return SvgPicture.asset(
      asset,

    );
  }


  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.only(left: 35, bottom: 10),
            child: Text(
              'Leaderboard',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
          ),
        ),

        Container(
          height: 220,
          width: 350,
          child: ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];

              return Card(
                elevation: 3,
                color: Colors.white,
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(user.username[0].toUpperCase()),
                  ),
                  title: Text(
                    user.username,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  trailing: buildMedalIcon(index),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
