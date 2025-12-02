import 'package:flutter/material.dart';
import 'package:frontend/models/weekly_challenge_item.dart';
import 'package:frontend/widgets/daily_challenge_container.dart';
import 'package:provider/provider.dart';
import '../models/user.dart';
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
    if (!data.containsKey('error')) {
      final personalChallenge = WeeklyChallengeItem.fromJson(data);
      setState(() {
        challenges = [personalChallenge];
      });
    } else {
      print('Error fetching challenge: ${data['error']}');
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
    final userState = context.watch<UserState>();
    final user = userState.user;
    final userId = user?.id;

    // Only fetch if user exists and we haven't loaded the challenge yet
    if (userId != null && !_hasLoadedChallenge) {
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
                  Text('200'),
                  Text('points', style: TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            SizedBox(height: 60),
            DailyChallengeContainer(),
            if (challenges.isNotEmpty)
              WeeklyChallengeCard(challenges, 0, onClickDone as ValueChanged<int>, onIndexChanged)
            else
              CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}

