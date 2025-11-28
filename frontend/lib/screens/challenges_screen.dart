import 'package:flutter/material.dart';
import 'package:frontend/models/weekly_challenge_item.dart';
import 'package:frontend/widgets/daily_challenge_container.dart';
import '../widgets/weekly_challenge_card.dart';
import '../services/challenge_service.dart';

class ChallengesScreen extends StatefulWidget {
  @override
  _ChallengesScreenState createState() => _ChallengesScreenState();
}

class _ChallengesScreenState extends State<ChallengesScreen> {
  List<WeeklyChallengeItem> data = challengesData;

  WeeklyChallengeItem getWeeklyChallengeItem(int id){
     return data.firstWhere((c) => c.id == id);
  }

  void onClickDone(int id){
    setState(() {
      WeeklyChallengeItem challenge = getWeeklyChallengeItem(id);
      challenge.setIsCompleted();// Use toggleCompleted() instead of your broken setIsCompleted
    });
  }

  void onIndexChanged(int newIndex){
   print(data[newIndex]);
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              margin: EdgeInsets.only(right: 290),
              child: Column(
                children: [
                  Text('200'),
                  Text('points', style: TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            SizedBox(height: 60),
            DailyChallengeContainer(),
            WeeklyChallengeCard(challengesData, 0, onClickDone, onIndexChanged),
          ],
        ),
      ),
    );
  }
}
