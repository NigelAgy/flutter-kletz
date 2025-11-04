import 'package:flutter/material.dart';
import '../models/challenge.dart';
import 'challenge_detail_screen.dart';

class OtherUsersScreen extends StatefulWidget {
  const OtherUsersScreen({super.key});

  @override
  State createState() => _OtherUsersScreenState();
}

class _OtherUsersScreenState extends State {
  final List socialChallenges = [
    Challenge(
      title: "Compliment a Stranger",
      description:
      "Give a genuine compliment to someone you don’t know and notice their reaction.",
      imageUrl: "assets/images/img.png",
    ),
    Challenge(
      title: "Reconnect with a Friend",
      description:
      "Reach out to an old friend via message or call and have a meaningful conversation.",
      imageUrl: "assets/images/img.png",
    ),
    Challenge(
      title: "Listen More, Talk Less",
      description:
      "During your next conversation, focus on actively listening and asking questions instead of dominating the discussion.",
      imageUrl: "assets/images/img.png",
    ),
    Challenge(
      title: "Share a Personal Story",
      description:
      "Open up about a personal experience with someone new to build trust and connection.",
      imageUrl: "assets/images/img.png",
    ),
    Challenge(
      title: "Organize a Group Activity",
      description:
      "Plan a small social activity or game with friends or colleagues to encourage interaction.",
      imageUrl: "assets/images/img.png",
    ),
  ];

  Future<List> _loadChallenges() async {
    await Future.delayed(const Duration(seconds: 4));
    return socialChallenges;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Other Users')),
      body: FutureBuilder<List>(
        future: _loadChallenges(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          return ListView(
            padding: const EdgeInsets.all(8),
            children: snapshot.data!.map((challenge) =>
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      PageRouteBuilder(
                        transitionDuration: const Duration(milliseconds: 1000),
                        pageBuilder: (context, animation, secondaryAnimation) {
                          return ChallengeDetailScreen(challenge: challenge);
                        },
                        transitionsBuilder: (context, animation, secondaryAnimation, child) {
                          // You can customize the animation. FadeTransition is simple and smooth.
                          return FadeTransition(
                            opacity: animation,
                            child: child,
                          );
                        },
                      ),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.black, width: 2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Hero(
                          tag: challenge.title,
                          child: Image.asset(
                            challenge.imageUrl,
                            height: 150,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          challenge.title,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          challenge.description,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                )

            )
                .toList(),
          );
        },
      ),
    );

  }
}