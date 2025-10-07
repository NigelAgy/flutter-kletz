import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewModels/general_state.dart';

class ChallengesScreenBody extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final state = Provider.of<GeneralState>(context);
    return Column(
      children: [
        Text("This is the challenges screen"),
        Text("Challenge 1"),
        Text("Challenge 2"),
        Text("Challenge 3"),
        ElevatedButton(
          child: Text("Update Home Score"),
          onPressed: () {
            state.updateScore();
          },
        ),
      ],
    );
  }
}
