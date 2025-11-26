import 'package:flutter/material.dart';
import 'daily_challenge_card.dart';

class DailyChallengeContainer extends StatefulWidget {
  @override
  State<DailyChallengeContainer> createState() => _DailyChallengeContainerState();
}

class _DailyChallengeContainerState extends State<DailyChallengeContainer> {
  bool isCompleted = false;

  @override
  Widget build(BuildContext context) {
    return DailyChallengeCard(
      title: "Daily Challenge",
      description: "Say hi to someone you don't know.",
      deadline: DateTime.now().copyWith(
        hour: 23,
        minute: 59,
        second: 59,
      ),
      isCompleted: isCompleted,
      onClickDone: () {
        setState(() {
          isCompleted = true;
        });
      },
    );
  }
}
