import 'package:flutter/material.dart';

class NearbyUserRow extends StatelessWidget {
  const NearbyUserRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
        children: [
          Container(child: Text('userabc'),),
          ElevatedButton(onPressed: ()=> print('hello'), child: Text("connect"))

    ]);
  }
}
