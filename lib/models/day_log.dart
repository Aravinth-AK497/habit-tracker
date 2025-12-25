class DayLog {
  final DateTime date;
  final int completedCount;
  final int totalHabits;
  final bool isWin; // True if completed >= 70% (Partial) or 100% (Perfect)

  DayLog({
    required this.date,
    required this.completedCount,
    required this.totalHabits,
    this.isWin = false,
  });

  DayLog copyWith({
     DateTime? date,
     int? completedCount,
     int? totalHabits,
     bool? isWin,
  }) {
    return DayLog(
      date: date ?? this.date,
      completedCount: completedCount ?? this.completedCount,
      totalHabits: totalHabits ?? this.totalHabits,
      isWin: isWin ?? this.isWin,
    );
  }
}
