import 'storage.dart';
import 'package:hive/hive.dart'; // Still needed for logging if kept here, or move log to Storage too? 
// User request kept logs in engine/dialog mostly. 
// Ideally Storage should handle logs too, but let's stick to system variables first as requested.
// Actually, user said "Storage.clearSystem()" should clear everything.
// The user provided prompt didn't strictly move logs to 'Storage' class accessor for 'get', but 'clearSystem' in prompt implies clearing storage.
// I'll keep logging direct for now unless I wrap it, but I implemented `clearSystem` to clear both boxes in `storage.dart`.

import '../models/cycle.dart';
import '../models/identity.dart'; // For Phase enum if needed

enum Phase {
  dormant,
  awakened,
  active,
  ascended,
  monarch,
}

class SystemEngine {
  // static final _box = Hive.box('system'); // Removed
  static final _logBox = Hive.box('system_logs'); // Keeping logs direct for now for simplicity of 'add', or should I move it?
  // User strict rule: "UI NEVER talks to Hive directly". SystemEngine is NOT UI.
  // So SystemEngine talking to Hive for logs is "okay", but Storage wrapper is cleaner.
  // I will leave logs direct in Engine for adding, but use Storage for system vars.

  int xp;
  int failuresThisCycle;
  DateTime lastEvaluatedDate;
  bool hardMode;
  DateTime? xpFreezeUntil;

  SystemEngine({
    required this.xp,
    required this.failuresThisCycle,
    required this.lastEvaluatedDate,
    this.hardMode = true,
    this.xpFreezeUntil,
  });

  // 🔁 Load
  factory SystemEngine.load() {
    return SystemEngine(
      xp: Storage.xp,
      failuresThisCycle: Storage.failures,
      lastEvaluatedDate: DateTime.tryParse(Storage.lastDate) ?? DateTime(2000),
      hardMode: Storage.hardMode,
      xpFreezeUntil: Storage.xpFreezeUntil != null ? DateTime.tryParse(Storage.xpFreezeUntil!) : null,
    );
  }

  // 💾 Save
  void save() {
    Storage.saveSystem(
      xp: xp,
      failures: failuresThisCycle,
      lastDate: lastEvaluatedDate,
      hardMode: hardMode,
      xpFreezeUntil: xpFreezeUntil,
    );
  }
  
  Future<void> fullReset() async {
    xp = 0;
    failuresThisCycle = 0;
    lastEvaluatedDate = DateTime(2000);
    xpFreezeUntil = null;
    hardMode = true;
    await Storage.clearSystem();
  }

  // 🔢 LEVEL (static)
  int get level => (xp ~/ 70) + 1;

  // 🟣 PHASE (derived, static)
  Phase get phase {
    // Hard Mode Override: If frozen, visually drop to Dormant?
    // User: "Phase visually drops to DORMANT" [Failure 4]
    // We check if we are currently frozen.
    if (_isFrozen()) {
      return Phase.dormant; 
    }
  
    final lv = level;
    if (lv == 1) return Phase.dormant;
    if (lv <= 3) return Phase.awakened;
    if (lv <= 5) return Phase.active;
    if (lv <= 7) return Phase.ascended;
    return Phase.monarch;
  }
  
  bool _isFrozen() {
    if (xpFreezeUntil == null) return false;
    return DateTime.now().isBefore(xpFreezeUntil!);
  }

  String get phaseName {
    if (_isFrozen()) return "DORMANT (PENALTY)";
    
    switch (phase) {
      case Phase.dormant: return "DORMANT";
      case Phase.awakened: return "AWAKENED";
      case Phase.active: return "ACTIVE";
      case Phase.ascended: return "ASCENDED";
      case Phase.monarch: return "MONARCH";
    }
  }
  
  // Mapping to old Identity model phase
  AwakeningPhase get identityPhase {
     // If frozen, return Dormant
     if (_isFrozen()) return AwakeningPhase.dormant;
     
     switch (phase) {
      case Phase.dormant: return AwakeningPhase.dormant;
      case Phase.awakened: return AwakeningPhase.awakened;
      case Phase.active: return AwakeningPhase.ascending; 
      case Phase.ascended: return AwakeningPhase.relentless; 
      case Phase.monarch: return AwakeningPhase.relentless; 
      default: return AwakeningPhase.dormant;
    }
  }

  void autoEvaluateOnOpen({
    required DateTime now,
    required int completedYesterday,
    required int totalYesterday,
  }) {
    final today = DateTime(now.year, now.month, now.day);
    final last = DateTime(
      lastEvaluatedDate.year,
      lastEvaluatedDate.month,
      lastEvaluatedDate.day,
    );

    if (today.isAfter(last)) {
      evaluateDay(
        completed: completedYesterday,
        total: totalYesterday,
        today: today,
      );
      save();
    }
  }

  /// 🔄 MUST be called once per day
  void evaluateDay({
    required int completed,
    required int total,
    required DateTime today,
  }) {
    if (_isSameDay(today, lastEvaluatedDate)) return;
    
    // Check Freeze Expiry
    if (xpFreezeUntil != null && today.isAfter(xpFreezeUntil!)) {
      xpFreezeUntil = null; // Thaw
      _log("Penalty lifted. Growth resumed.");
    }

    if (total > 0 && completed == total) {
      if (_isFrozen()) {
         _log("Perfect day, but system frozen. 0 XP.");
      } else {
         xp += 10;
      }
    } else if (total > 0 && completed / total >= 0.7) {
      if (_isFrozen()) {
        _log("Partial day. System frozen. 0 XP.");
      } else {
        xp += 5;
      }
    } else {
      applyPenalty();
    }
    
    if (xp < 0) xp = 0;

    lastEvaluatedDate = today;
    save();
  }

  void applyPenalty() {
    failuresThisCycle++;
    
    // Penalty Levels (PER CYCLE)
    if (failuresThisCycle == 1) {
      xp -= 10;
      _log("Daily quest incomplete. Growth denied.");
    } else if (failuresThisCycle == 2) {
      xp -= 20;
      _log("Repeated failure. Extra task enforced.");
      // TODO: Set forceExtra flag if managed here
    } else if (failuresThisCycle == 3) {
      xp -= 30;
      _log("Cycle failed. System locked.");
    } else if (failuresThisCycle >= 4) {
      // Hard Mode: 4th Failure -> Freeze
      if (hardMode) {
        xpFreezeUntil = DateTime.now().add(const Duration(days: 3));
        _log("CRITICAL FAILURE. XP FROZEN FOR 3 DAYS.");
      } else {
        xp -= 40; // Default scaling if not hard mode, but strict mode implies this IS the rule
        _log("Critical Failure. Progression Halt.");
      }
    }
    
    if (xp < 0) xp = 0;
    save();
  }
  
  void _log(String text) {
    _logBox.add({
      'date': DateTime.now().toIso8601String(),
      'text': text,
    });
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year &&
        a.month == b.month &&
        a.day == b.day;
  }
}
