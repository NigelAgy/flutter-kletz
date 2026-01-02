class HistoryEntry {
  final String date;
  final int amountCompleted;

  HistoryEntry({required this.date, required this.amountCompleted});

  factory HistoryEntry.fromJson(Map<String, dynamic> json) {
    return HistoryEntry(
      date: json['date'],
      amountCompleted: json['amountCompleted'],
    );
  }
}
