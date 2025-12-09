import 'package:flutter/material.dart';
import 'package:frontend/screens/challenges_screen.dart';
import 'package:frontend/screens/enter_email_screen.dart';
import 'package:frontend/widgets/animated_boxes_screen.dart';

class StartUpScreen extends StatefulWidget {
  const StartUpScreen({super.key});

  @override
  State<StatefulWidget> createState() => _StartUpScreenState();
}

class _StartUpScreenState extends State<StartUpScreen> {
  final String expectedToken = 'token';

  Future<String> getToken() async {
    try {
      await Future.delayed(const Duration(seconds: 5));
      return 'tokenNope';
    } catch (e) {
      print(e);
      return '';
    }
  }

  Future<void> goToNextScreen() async {
    String storageToken = await getToken();
    if (storageToken == expectedToken) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => ChallengesScreen()),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => EmailEntryScreen()),
      );
    }
  }

  @override
  void initState() {
    super.initState();
     goToNextScreen();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Container(
          color: Color(0xFFE4D9FF),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 60,
            children: [
              AnimatedBoxes(),

            ],
          ),
        ),
      ),
    );
  }
}
