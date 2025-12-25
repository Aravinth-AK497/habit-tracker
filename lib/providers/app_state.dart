import 'package:flutter/foundation.dart';
import '../models/identity.dart';
import '../models/quest.dart';
import '../models/cycle.dart';
import '../services/motivation_service.dart';
import '../services/system_engine.dart';

class AppState extends ChangeNotifier {
  final MotivationService _motivationService = MotivationService();
  final SystemEngine systemEngine; // Public Final

  UserIdentity _identity = UserIdentity();
  List<Quest> _quests = [];
  Cycle? _activeCycle; 
  bool _hasSeenAwakening = false;
  
  // Getters
  UserIdentity get identity => _identity;
  List<Quest> get quests => _quests;
  Cycle? get activeCycle => _activeCycle;
  bool get hasSeenAwakening => _hasSeenAwakening;
  
  // Computed
  List<Quest> get todaysPlan => _quests.where((q) => !q.isCompleted && q.isScheduledForToday).toList();
  List<Quest> get completedQuests => _quests.where((q) => q.isCompleted && q.isScheduledForToday).toList();
  double get dailyProgress => todaysPlan.isEmpty && completedQuests.isEmpty ? 0.0 : completedQuests.length / (todaysPlan.length + completedQuests.length);

  AppState() : systemEngine = SystemEngine.load() {
    _syncStateFromEngine();
  }

  void startNewCycle(int durationDays, List<Quest> startingQuests) {
    _activeCycle = Cycle(
      startDate: DateTime.now(),
      durationDays: durationDays,
      xp: 0,
      level: 1,
      failures: 0,
    );
    _quests = startingQuests;
    _identity = _identity.copyWith(phase: AwakeningPhase.dormant);
    notifyListeners();
  }
  
  bool get isCycleActive => _activeCycle != null && _activeCycle!.status == CycleStatus.active;

  void completeQuest(String questId) {
    final index = _quests.indexWhere((q) => q.id == questId);
    if (index != -1 && !_quests[index].isCompleted) {
      _quests[index] = _quests[index].copyWith(isCompleted: true);
      _identity = _identity.copyWith(
        questsCompleted: _identity.questsCompleted + 1,
      );
      notifyListeners();
    }
  }
  
  void undoQuest(String questId) {
     final index = _quests.indexWhere((q) => q.id == questId);
    if (index != -1 && _quests[index].isCompleted) {
      _quests[index] = _quests[index].copyWith(isCompleted: false);
      _identity = _identity.copyWith(
        questsCompleted: _identity.questsCompleted - 1,
      );
      notifyListeners();
    }
  }

  void completeAwakening() {
    _hasSeenAwakening = true;
    notifyListeners();
  }
  
  String getMotivationQuote() {
    return _motivationService.getQuote();
  }
  
  // --- SYSTEM ENGINE INTEGRATION ---
  
  // Called daily by HomeScreen
  void checkDayLogic() {
    if (_activeCycle == null) return;
    
    // 1. Calculate Yesterday's Stats
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    // Simplification: We assume current `_quests` state represents "Last Check".
    // If user opens app first time today, `isCompleted` flags are from Yesterday (or last use).
    final totalYesterday = _quests.length; 
    final completedYesterday = _quests.where((q) => q.isCompleted).length;
    
    // 2. Run Engine (Auto Evaluate)
    systemEngine.autoEvaluateOnOpen(
      now: DateTime.now(),
      completedYesterday: completedYesterday,
      totalYesterday: totalYesterday,
    );
    
    // 3. Sync & Reset
    // If Engine updated `lastEvaluatedDate` to Today, it means we just processed Yesterday.
    // Reset Day
    if (systemEngine.lastEvaluatedDate.year == DateTime.now().year &&
        systemEngine.lastEvaluatedDate.month == DateTime.now().month &&
        systemEngine.lastEvaluatedDate.day == DateTime.now().day) {
       
       // Only reset if we actually evaluated TODAY (meaning new day)
       // Check if quests are dirty (completed > 0)?
       if (completedYesterday > 0) {
         for (var i = 0; i < _quests.length; i++) {
            _quests[i] = _quests[i].copyWith(isCompleted: false);
         }
         notifyListeners();
       }
    }
    
    _syncStateFromEngine();
  }

  void _syncStateFromEngine() {
    if (_identity.phase != systemEngine.identityPhase) {
      _identity = _identity.copyWith(phase: systemEngine.identityPhase);
    }
    
    if (_activeCycle != null) {
      _activeCycle = _activeCycle!.copyWith(
        xp: systemEngine.xp,
        failures: systemEngine.failuresThisCycle,
        level: systemEngine.level,
        lastEvaluatedDate: systemEngine.lastEvaluatedDate
      );
    }
    notifyListeners();
  }
  void resetSystem() async {
    // 1. Wipe Engine Data via Engine
    await systemEngine.fullReset();
    
    // 2. Reset AppState
    _activeCycle = null;
    _quests = [];
    _identity = UserIdentity(); // Reset phase/stats
    _hasSeenAwakening = false; // Show onboarding again? Maybe.
    
    notifyListeners();
  }
}
