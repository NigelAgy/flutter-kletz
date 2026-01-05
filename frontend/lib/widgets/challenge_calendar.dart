import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:frontend/models/history_entry.dart';
import 'package:frontend/styles/colors.dart';

class ChallengeCalendar extends StatefulWidget {
  final List<HistoryEntry> history;

  const ChallengeCalendar({Key? key, required this.history}) : super(key: key);

  @override
  State<ChallengeCalendar> createState() => _ChallengeCalendarState();
}

class _ChallengeCalendarState extends State<ChallengeCalendar> {
  DateTime _currentMonth = DateTime.now();

  void _prevMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1);
    });
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  Widget build(BuildContext context) {
    final daysInMonth = DateUtils.getDaysInMonth(_currentMonth.year, _currentMonth.month);
    final firstDayOfMonth = DateTime(_currentMonth.year, _currentMonth.month, 1);
    final dayOffset = firstDayOfMonth.weekday - 1; // Mon=1 -> 0 offset

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(onPressed: _prevMonth, icon: const Icon(Icons.arrow_back_ios, size: 16)),
              Text(
                DateFormat('MMMM').format(_currentMonth).toUpperCase(),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              IconButton(onPressed: _nextMonth, icon: const Icon(Icons.arrow_forward_ios, size: 16)),
            ],
          ),
          const SizedBox(height: 10),
          // Weekday headers
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
                .map((day) => Expanded(
                      child: Center(
                        child: Text(
                          day,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                        ),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 10),
          // Days Grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: daysInMonth + dayOffset,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemBuilder: (context, index) {
              if (index < dayOffset) return const SizedBox.shrink();

              final day = index - dayOffset + 1;
              final date = DateTime(_currentMonth.year, _currentMonth.month, day);
              
              // Check history
              final entry = widget.history.firstWhere(
                (h) {
                   // h.date is String, parse it
                   try {
                     final hDate = DateTime.parse(h.date);
                     return _isSameDay(hDate, date);
                   } catch (e) {
                     return false;
                   }
                },
                orElse: () => HistoryEntry(date: '', amountCompleted: 0),
              );

              bool isCompleted = entry.amountCompleted > 0;
              // bool isStreak = isCompleted && entry.amountCompleted > 2; // Example logic for "fire"

              return Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCompleted ? appColors.darkBlue : Colors.grey.withValues(alpha: 0.2),
                ),
                child: Center(
                  child: isCompleted
                      // ? const Text('🔥', style: TextStyle(fontSize: 14))
                      ? const Icon(Icons.check, size: 16, color: Colors.white)
                      : null,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

