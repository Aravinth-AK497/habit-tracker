enum AwakeningPhase {
  dormant("DORMANT"),
  stirring("STIRRING"),
  awakened("AWAKENED"),
  ascending("ASCENDING"),
  relentless("RELENTLESS");

  final String label;
  const AwakeningPhase(this.label);
}

class UserIdentity {
  final AwakeningPhase phase;
  final int activeDays; // Total days user opened app
  final int questsCompleted; // Total lifetime quests
  final int currentStreak; // Optional, for internal tracking, not showing prominently

  UserIdentity({
    this.phase = AwakeningPhase.dormant,
    this.activeDays = 0,
    this.questsCompleted = 0,
    this.currentStreak = 0,
  });

  UserIdentity copyWith({
    AwakeningPhase? phase,
    int? activeDays,
    int? questsCompleted,
    int? currentStreak,
  }) {
    return UserIdentity(
      phase: phase ?? this.phase,
      activeDays: activeDays ?? this.activeDays,
      questsCompleted: questsCompleted ?? this.questsCompleted,
      currentStreak: currentStreak ?? this.currentStreak,
    );
  }

  // Logic to determine next phase could go here or in provider
  AwakeningPhase calculateNextPhase() {
    // Example logic:
    // Dormant -> Stirring (1 day active)
    // Stirring -> Awakened (7 days active)
    // Awakened -> Ascending (30 days active)
    // Ascending -> Relentless (100 days active)
    
    if (activeDays >= 100) return AwakeningPhase.relentless;
    if (activeDays >= 30) return AwakeningPhase.ascending;
    if (activeDays >= 7) return AwakeningPhase.awakened;
    if (activeDays >= 1) return AwakeningPhase.stirring;
    return AwakeningPhase.dormant;
  }
}
