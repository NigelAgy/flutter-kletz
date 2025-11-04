import 'package:flutter/material.dart';

class RotatingSquare extends StatefulWidget {
  @override
  State<RotatingSquare> createState() => _RotatingSquareState();
}

class _RotatingSquareState extends State<RotatingSquare> {
  double _angle = 0; // in turns (1 turn = 360°)

  void _rotate() {
    setState(() {
      _angle += 0.25; // rotates 90° (0.25 turns) each tap
    });
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GestureDetector(
        onTap: _rotate,
        child: Container(
          width: 200,
          height: 100, // make it square to accommodate rotation
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.black, width: 1),
          ),
          child: AnimatedRotation(
            turns: _angle,
            duration: Duration(milliseconds: 800),
            curve: Curves.easeInOut,
            child: Align(
              alignment: Alignment.center,
              child: SizedBox(
                width: 50,
                height: 50,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.blue,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
