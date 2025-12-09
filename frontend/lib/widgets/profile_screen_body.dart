import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewModels/general_state.dart';
import '../generated/l10n.dart';

class ProfileScreenBody extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final state = Provider.of<GeneralState>(context);
    final loc = S.maybeOf(context); // localization instance with fallback

    int score = state.getScore();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          alignment: Alignment.center,
          height: 100,
          width: double.infinity,
          color: Colors.white,
          child: Text(loc?.profileTitle ?? 'Dit is het startscherm'),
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
