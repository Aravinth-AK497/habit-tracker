class Quest {
  final String id;
  final String title;
  final bool isCompleted;
  final List<int> frequency; // 1-7 (Mon-Sun), empty means Daily
  final String timeWindow; // "any", "morning", "evening"

  Quest({
    required this.id,
    required this.title,
    this.isCompleted = false,
    this.frequency = const [], 
    this.timeWindow = "any",
  });

  bool get isScheduledForToday {
     if (frequency.isEmpty) return true;
     final weekday = DateTime.now().weekday;
     return frequency.contains(weekday);
  }

  Quest copyWith({
    String? id,
    String? title,
    bool? isCompleted,
    List<int>? frequency,
    String? timeWindow,
  }) {
    return Quest(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      frequency: frequency ?? this.frequency,
      timeWindow: timeWindow ?? this.timeWindow,
    );
  }
}
