import 'package:flutter/cupertino.dart';

class OtherUsersScreenBody extends StatelessWidget{
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("This should be the other users screen."),
        Text("Elvira"),
        Text("Samy"),
        Text("Luis"),
        Text("Nigel"),
      ],
    );
  }
}