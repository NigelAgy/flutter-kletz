import 'dart:async';
import 'package:flutter/material.dart';

class DailyChallengeCard extends StatefulWidget {
  final String title;
  final String description;
  final DateTime deadline;       // end of the day
  final bool isCompleted;
  final VoidCallback onClickDone;

  const DailyChallengeCard({
    required this.title,
    required this.description,
    required this.deadline,
    required this.isCompleted,
    required this.onClickDone,
    super.key,
  });

  @override
  State<DailyChallengeCard> createState() => _DailyChallengeCardState();
}

class _DailyChallengeCardState extends State<DailyChallengeCard> {
  late Duration remaining;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    _updateRemaining();
    _startTimer();
  }

  void _updateRemaining() {
    final now = DateTime.now();
    remaining = widget.deadline.difference(now);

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
      width: 350,
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Color(0xFFE4D9FF),
        borderRadius: BorderRadius.circular(17),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 3,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title row
          Row(
            children: [
              Icon(Icons.wb_sunny_outlined, size: 22),
              SizedBox(width: 8),
              Text(
                widget.title,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),

          SizedBox(height: 8),

          Text(
            widget.description,
            style: TextStyle(fontSize: 15),
          ),

          SizedBox(height: 16),

          // Timer + Done
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  widget.isCompleted
                      ? "Complete"
                      : _formatDuration(remaining),
                  style: TextStyle(fontSize: 18),
                ),
              ),

              ElevatedButton(
                onPressed: widget.isCompleted ? null : widget.onClickDone,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Color(0xFF2F793A),
                  disabledBackgroundColor: Colors.grey.shade300,
                  padding: EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: BorderSide(color: Color(0xFF2F793A)),
                  ),
                ),
                child: Text("Done"),
              ),
            ],
          )
        ],
      ),
    );
  }
}
