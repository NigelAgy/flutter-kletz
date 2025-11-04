import 'package:flutter/material.dart';

class HeartButton extends StatefulWidget {
  @override
  State<HeartButton> createState() => _HeartButtonState();
}

class _HeartButtonState extends State<HeartButton> {
  bool _liked = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _liked ? 1.5 : 1.0,
      duration: Duration(seconds: 1),
      curve: Curves.easeInOut,
      child: IconButton(
        icon: Icon(Icons.favorite),
        color: _liked ? Colors.blue : Colors.grey,
        onPressed: () => {
          setState(() {
            _liked = !_liked;
          }),
        },
      ),
    );
  }
}
