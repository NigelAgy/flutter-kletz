import 'package:flutter/material.dart';

class MovingSquare extends StatefulWidget {
  const MovingSquare({Key? key}) : super(key: key);

  @override
  State<MovingSquare> createState() => _MovingSquareState();
}

class _MovingSquareState extends State<MovingSquare> {
  bool _movedRight = false;

  void toggleMove() {
    setState(() {
      _movedRight = !_movedRight;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: toggleMove, // <-- now the GestureDetector is inside this widget
      child: Container(
        width: 200,
        height: 100,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.black, width: 1),
        ),
        child: AnimatedAlign(
          alignment: _movedRight ? Alignment.centerRight : Alignment.centerLeft,
          duration: const Duration(seconds: 1),
          curve: Curves.easeInOut,
          child: Container(width: 50, height: 50, color: Colors.blue),
        ),
      ),
    );
  }
}
