import 'dart:math';

import 'package:flutter/material.dart';
import 'package:frontend/styles/colors.dart';
import '../models/history_entry.dart';

class ChallengeChart extends StatelessWidget {
  final List<HistoryEntry> history;

  const ChallengeChart({super.key, required this.history});

  @override
  Widget build(BuildContext context) {
    // Map entries to weekdays
    Map<String, int> weekData = {
      'Mon': 0,
      'Tue': 0,
      'Wed': 0,
      'Thu': 0,
      'Fri': 0,
      'Sat': 0,
      'Sun': 0,
    };

    for (var entry in history) {
      DateTime date = DateTime.parse(entry.date);
      String dayLabel = _dayAbbreviation(date.weekday);
      weekData[dayLabel] = entry.amountCompleted;
    }

    // Determine maximum value to know how many lines to draw
    int maxCompleted = history.isEmpty
        ? 5
        : history.map((e) => e.amountCompleted).reduce((a, b) => a > b ? a : b);
    int yMax = max(maxCompleted, 5); // minimum 5 lines for visibility

    const double lineHeight = 20; // absolute height per unit
    final double chartHeight = lineHeight * yMax;

    return SizedBox(
      height: chartHeight + 30, // extra space for day labels
      width: 350,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Y axis labels
          Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: List.generate(yMax, (i) {
              int value = i + 1;
              return SizedBox(
                height: lineHeight,
                child: Center(
                  child: Text('$value', style: const TextStyle(fontSize: 12)),
                ),
              );
            }).reversed.toList(),
          ),
          const SizedBox(width: 8),
          // Bars and horizontal lines
          Expanded(
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                // Horizontal lines
                Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: List.generate(yMax, (i) {
                    return SizedBox(
                      height: lineHeight,
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: Container(
                          width: double.infinity,
                          height: 1,
                          color: Colors.grey.withValues(alpha: 0.3),
                        ),
                      ),
                    );
                  }).reversed.toList(),
                ),
                // Bars
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: weekData.entries.map((entry) {
                    // Absolute bar height: value * lineHeight
                    double barHeight = entry.value * lineHeight;

                    return Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          width: 20,
                          height: barHeight,
                          decoration: BoxDecoration(
                            color: appColors.darkBlue,
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(entry.key, style: const TextStyle(fontSize: 12)),
                      ],
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _dayAbbreviation(int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return 'Mon';
      case DateTime.tuesday:
        return 'Tue';
      case DateTime.wednesday:
        return 'Wed';
      case DateTime.thursday:
        return 'Thu';
      case DateTime.friday:
        return 'Fri';
      case DateTime.saturday:
        return 'Sat';
      case DateTime.sunday:
        return 'Sun';
      default:
        return '';
    }
  }
}
