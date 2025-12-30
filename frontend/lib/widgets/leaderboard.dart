import 'package:flutter/material.dart';
import '../models/leaderboard_user.dart';

class Leaderboard extends StatelessWidget {
  final List<LeaderboardUser> users;

  const Leaderboard({super.key, required this.users});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.only(left: 30),
            child: Text(
              'Leaderboard',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
          ),
        ),

        Container(
          height: 255,
          width: 350,
          child: ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];

              return Card(
                color: Colors.white,
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(user.username[0].toUpperCase()),
                  ),
                  title: Text(
                    user.username,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  trailing: Text('#${(index + 1).toString()}'),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
