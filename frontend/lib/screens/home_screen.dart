import 'package:flutter/material.dart';
import 'package:frontend/widgets/animated_heart.dart';
import 'package:frontend/widgets/rotating_square.dart';
import 'package:frontend/widgets/moving_square.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _big = false;
  bool bigIcon = false;

  void popAnimation() async{
    setState(() => _big = true);
    await Future.delayed(Duration(seconds: 1));
    setState(() => _big = false);
  }

  void popIcon() async{
    setState(() => bigIcon = true);
    await Future.delayed(Duration(milliseconds: 500));
    setState(() => bigIcon = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Simple Animation")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Implicit Animation',
              style: TextStyle(fontSize: 20.0),
            ),

            SizedBox(height: 20),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(
                  color: Colors.black,
                  width: 1
                )
              ),
              width: 200,
              height: 100,
              child:
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Like me!'),
                      HeartButton(),
                    ],
                  )
            ),
            SizedBox(height: 10),
            MovingSquare(),
            SizedBox(height: 10),
            RotatingSquare()
          ],
        ),
      ),
    );
  }
}

