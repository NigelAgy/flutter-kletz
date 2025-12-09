import 'package:flutter/material.dart';
import 'package:frontend/models/challenge_item.dart';
import 'package:frontend/widgets/daily_challenge_card.dart';
import 'package:provider/provider.dart';
import '../viewModels/user_state.dart';
import '../widgets/weekly_challenge_card.dart';
import '../services/challenge_service.dart';

class ChallengesScreen extends StatefulWidget {
  @override
  _ChallengesScreenState createState() => _ChallengesScreenState();
}

class _ChallengesScreenState extends State<ChallengesScreen> {
  List<ChallengeItem> personalChallenges = [];
  ChallengeItem? dailyChallenge = null;
  bool _hasLoadedChallenge = false; // prevent multiple fetches
  // e.g., 1 minute from now



  void _loadPersonalChallenge(String userId) async {
    ChallengeService service = ChallengeService();
    final data = await service.getPersonalChallenges(userId);

    if (data.isNotEmpty) {
      final fetchedChallenges = data.map((json) => ChallengeItem.fromJson(json)).toList();
      setState(() {
        personalChallenges = fetchedChallenges;
      });
    }
  }

 void _loadDailyChallenge(String userId) async {
 ChallengeService service = ChallengeService();
 final data = await service.getDailyChallenge(userId);
 ChallengeItem newDailyChallenge = ChallengeItem.fromJson(data);
 setState(() {
   dailyChallenge = newDailyChallenge;
 });
  }

  void onClickDone(String userChallengeId) async {
    ChallengeService service = ChallengeService();
    final success = await service.completeChallenge(userChallengeId);

    if(success){
      setState(() {
        // Update local state
        final index = personalChallenges.indexWhere((c) => c.id == userChallengeId);
        if(index != -1) personalChallenges[index].isCompleted = true;

        if(dailyChallenge != null && dailyChallenge!.id == userChallengeId){
          dailyChallenge!.isCompleted = true;
        }
      });
    }
  }

  void onIndexChanged(int newIndex){
    print(personalChallenges[newIndex]);
  }
  

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserState>().user!;
    final userId = user.id;


    // Only fetch if user exists and we haven't loaded the challenge yet
    if (!_hasLoadedChallenge) {
      _hasLoadedChallenge = true; // mark as fetched
      _loadPersonalChallenge(userId);
      _loadDailyChallenge(userId);
    }


    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            DailyChallengeCard(
              dailyChallenge?.title ?? 'No Title',
              dailyChallenge?.description ?? '',
                DateTime.now().add(Duration(minutes: 1)),
              dailyChallenge?.isCompleted ?? false,
              dailyChallenge != null
                  ? () => onClickDone(dailyChallenge!.id)
                  : () {},
            ),
            if (personalChallenges.isNotEmpty)
              WeeklyChallengeCard(personalChallenges, 0, (index) => onClickDone(personalChallenges[index].id), onIndexChanged)
            else
              CircularProgressIndicator()
          ],
        ),
      ),
    );
  }
}



