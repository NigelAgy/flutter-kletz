import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewModels/general_state.dart';

class HomeScreenBody extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final state = Provider.of<GeneralState>(context);
    int score = state.getScore();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          alignment: Alignment.center,
          height: 100,
          width: double.infinity,
          color: Colors.white,
          child: Text("This should be the Homescreen"),
        ),
        Text('$score Points'),
        ElevatedButton(
          child: Text("Reset Score"),
          onPressed: () {
            state.resetScore();
          },
        ),
      ],
    );
  }
}
