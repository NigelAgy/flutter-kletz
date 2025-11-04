import 'package:flutter/material.dart';
import 'package:frontend/widgets/growing_square.dart';

class ChallengesScreen extends StatefulWidget {
  const ChallengesScreen({super.key});

  @override
  State<ChallengesScreen> createState() => _ChallengesScreenState();
}

class _ChallengesScreenState extends State<ChallengesScreen> {



  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text('Explicit Animation'),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('example of explicit Animation'),
              SizedBox(height: 20),
              GrowingSquare()
            ],
          ),
        )
    );
  }
}


