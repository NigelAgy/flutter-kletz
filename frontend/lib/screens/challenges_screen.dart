import 'package:flutter/material.dart';
import 'package:frontend/models/weekly_challenge_item.dart';
import 'package:frontend/screens/enter_email_screen.dart';
import 'package:frontend/widgets/daily_challenge_container.dart';
import 'package:provider/provider.dart';
import '../viewModels/user_state.dart';
import '../widgets/weekly_challenge_card.dart';
import '../services/challenge_service.dart';

class ChallengesScreen extends StatefulWidget {
  @override
  _ChallengesScreenState createState() => _ChallengesScreenState();
}

class _ChallengesScreenState extends State<ChallengesScreen> {
  List<WeeklyChallengeItem> challenges = [];
  bool _hasLoadedChallenge = false; // prevent multiple fetches

  // Async method to fetch the challenge
  void _loadPersonalChallenge(String userId) async {
    ChallengeService service = ChallengeService();
    final data = await service.getPersonalChallenges(userId);

    if (data.isNotEmpty) {
      // Map each challenge in the list to WeeklyChallengeItem
      final personalChallenges = data
          .map((challengeJson) => WeeklyChallengeItem.fromJson(challengeJson))
          .toList();

      setState(() {
        challenges = personalChallenges;
      });
    } else {
      print('No personal challenges found.');
    }
  }

  WeeklyChallengeItem getWeeklyChallengeItem(String id){
    return challenges.firstWhere((c) => c.id == id);
  }

  void onClickDone(String id){
    setState(() {
      //final challenge = getWeeklyChallengeItem(id);
      //challenge.setIsCompleted();
    });
  }

  void onIndexChanged(int newIndex){
    print(challenges[newIndex]);
  }
  

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserState>().user!;
    final userId = user.id;


    // Only fetch if user exists and we haven't loaded the challenge yet
    if (!_hasLoadedChallenge) {
      _hasLoadedChallenge = true; // mark as fetched
      _loadPersonalChallenge(userId);
    }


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
                  Text(user.username),
                  Text('200'),
                  Text('points', style: TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            SizedBox(height: 60),
            DailyChallengeContainer(),
            if (challenges.isNotEmpty)
              WeeklyChallengeCard(challenges, 0, (index) => onClickDone(challenges[index].id), onIndexChanged)
            else
              CircularProgressIndicator()
          ],
        ),
      ),
    );
  }
}

