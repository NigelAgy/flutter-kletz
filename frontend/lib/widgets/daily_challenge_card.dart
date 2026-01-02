import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import 'custom_button.dart';

class DailyChallengeCard extends StatefulWidget {
  final String title;
  final String description;
  final DateTime deadline; // end of the day
  final bool isCompleted;
  final VoidCallback onClickDone;

  const DailyChallengeCard(
    this.title,
    this.description,
    this.deadline,
    this.isCompleted,
    this.onClickDone, {
    super.key,
  });

  @override
  _DailyChallengeCardState createState() => _DailyChallengeCardState();
}

class _DailyChallengeCardState extends State<DailyChallengeCard> {

  late Duration remaining;
  late DateTime deadline;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    _setDeadlineToEndOfDay();
    _updateRemaining();
    _startTimer();
  }


  void _setDeadlineToEndOfDay() {
    final now = DateTime.now();
    // Set deadline to today at 23:59:59
    deadline = DateTime(now.year, now.month, now.day, 23, 59, 59);
  }

  void _updateRemaining() {
    final now = DateTime.now();
    remaining = deadline.difference(now);

    if (remaining.isNegative) {
      remaining = Duration.zero;
    }
  }

  void _startTimer() {
    timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (!mounted) return;

      if (widget.isCompleted) {
        timer.cancel();
        return;
      }

      setState(() {
        _updateRemaining();
      });

      if (remaining.inSeconds <= 0) {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return "${twoDigits(d.inHours)}:"
        "${twoDigits(d.inMinutes.remainder(60))}:"
        "${twoDigits(d.inSeconds.remainder(60))}";
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 30),
      width: 350,
      height: 190,
      decoration: BoxDecoration(
        color: Color(0xFFE4D9FF),
        borderRadius: BorderRadius.circular(17.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4), // shadow color
            spreadRadius: 1, // how much the shadow spreads
            blurRadius: 2, // blur effect
            offset: Offset(0, 3), // x and y offset
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Padding(
            padding: EdgeInsets.only(left: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                SvgPicture.asset("assets/icons/rising_sun.svg"),
                Text(
                  '  Daily Challenge',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          Text(widget.title,
              style: const TextStyle(fontSize: 20)
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Container(
                height: 50,
                width: 200,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.4), // shadow color
                      spreadRadius: 1, // how much the shadow spreads
                      blurRadius: 2, // blur effect
                      offset: Offset(0, 3), // x and y offset
                    ),
                  ],
                ),
                alignment: Alignment.center,
                // center the text
                child: Text(
                  _formatDuration(remaining),
                  style: TextStyle(
                    fontSize: 17,
                    color: Color(0xFF090909), // same color as button text
                  ),
                ),
              ),
              CustomButton(
                text: "Done",
                textColor: Color(0xFF2F793A),
                backgroundColor: Colors.white,
                onPressed: () => print("hello"),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
