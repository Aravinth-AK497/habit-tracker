enum CycleStatus {
  active,
  failed,
  completed,
}

class Cycle {
  final DateTime startDate;
  final int durationDays;
  final CycleStatus status;
  
  // System Fields
  final int xp;
  final int level;
  final int failures;
  final bool forceExtraHabit;
  final DateTime? lastEvaluatedDate;

  Cycle({
    required this.startDate,
    required this.durationDays,
    this.status = CycleStatus.active,
    this.xp = 0,
    this.level = 1,
    this.failures = 0,
    this.forceExtraHabit = false,
    this.lastEvaluatedDate,
  });

  DateTime get endDate => startDate.add(Duration(days: durationDays));
  
  int get daysRemaining {
    final now = DateTime.now();
    final end = endDate;
    return end.difference(now).inDays;
  }

  Cycle copyWith({
    DateTime? startDate,
    int? durationDays,
    CycleStatus? status,
    int? xp,
    int? level,
    int? failures,
    bool? forceExtraHabit,
    DateTime? lastEvaluatedDate,
  }) {
    return Cycle(
      startDate: startDate ?? this.startDate,
      durationDays: durationDays ?? this.durationDays,
      status: status ?? this.status,
      xp: xp ?? this.xp,
      level: level ?? this.level,
      failures: failures ?? this.failures,
      forceExtraHabit: forceExtraHabit ?? this.forceExtraHabit,
      lastEvaluatedDate: lastEvaluatedDate ?? this.lastEvaluatedDate,
    );
  }
}
