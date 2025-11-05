import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:frontend/widgets/daily_challenge_container.dart';
import 'package:frontend/widgets/personal_challenge_container.dart';

class ChallengesScreen extends StatefulWidget {
  @override
  _ChallengesScreenState createState() => _ChallengesScreenState();
}

class _ChallengesScreenState extends State<ChallengesScreen> {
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
              child:
                  Column(
                    children: [
                      Text('200'),
                      Text('points',
                      style: TextStyle(
                        fontWeight: FontWeight.bold
                      ),),
                    ],
                  )

            ),
            SizedBox(height: 60),
            DailyChallengeContainer(),
            PersonalChallengeContainer()
          ],
        ),
      ),
    );
  }
}
