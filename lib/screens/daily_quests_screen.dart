import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/quest_tile.dart';
import '../widgets/completion_overlay.dart';

class DailyQuestsScreen extends StatefulWidget {
  const DailyQuestsScreen({super.key});

  @override
  State<DailyQuestsScreen> createState() => _DailyQuestsScreenState();
}

class _DailyQuestsScreenState extends State<DailyQuestsScreen> {
  bool _showOverlay = false;

  void _triggerCompletion(AppState appState, String questId) {
    appState.completeQuest(questId);
    setState(() {
      _showOverlay = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final planned = appState.todaysPlan;
    final completed = appState.completedQuests;
    final identity = appState.identity;
    
    // Calculate progress for custom bar
    final total = appState.quests.length;
    final doneCount = completed.length;
    final progress = total == 0 ? 0.0 : doneCount / total;

    return Stack(
      children: [
        Container(
          decoration: AppTheme.mainGradient,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   // Header
                   Row(
                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                     children: [
                       Column(
                         crossAxisAlignment: CrossAxisAlignment.start,
                         children: [
                           Text("AWAKEN", style: Theme.of(context).textTheme.labelLarge),
                           // Simplified date 
                           Text("TODAY", style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey)),
                         ],
                       ),
                       Container(
                         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                         decoration: BoxDecoration(
                           color: AppTheme.accentColor.withOpacity(0.2),
                           borderRadius: BorderRadius.circular(20),
                           border: Border.all(color: AppTheme.accentColor.withOpacity(0.5)),
                         ),
                         child: Text(
                           "PHASE: ${identity.phase.label}",
                           style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.accentColor),
                         ),
                       )
                     ],
                   ),
                   const SizedBox(height: 32),
                   
                   Expanded(
                     child: ListView(
                       children: [
                         // PLAN SECTION
                         if (planned.isNotEmpty) ...[
                           Padding(
                             padding: const EdgeInsets.only(left: 16, bottom: 8),
                             child: Text("PLAN", style: Theme.of(context).textTheme.bodySmall?.copyWith(letterSpacing: 2)),
                           ),
                           ...planned.map((quest) => QuestTile(
                             quest: quest,
                             onTap: () => _triggerCompletion(appState, quest.id),
                           )),
                         ],
                         
                         if (planned.isNotEmpty && completed.isNotEmpty)
                           const SizedBox(height: 32),
                           
                         // COMPLETED SECTION
                         if (completed.isNotEmpty) ...[
                            Padding(
                             padding: const EdgeInsets.only(left: 16, bottom: 8),
                             child: Text("COMPLETED", style: Theme.of(context).textTheme.bodySmall?.copyWith(letterSpacing: 2)),
                           ),
                           ...completed.map((quest) => QuestTile(
                             quest: quest,
                             onTap: () => appState.undoQuest(quest.id),
                           )),
                         ]
                       ],
                     ),
                   ),
                   
                   // Bottom Progress
                   if (total > 0) ...[
                     Container(
                       height: 4,
                       width: double.infinity,
                       decoration: BoxDecoration(
                         color: Colors.white.withOpacity(0.1),
                         borderRadius: BorderRadius.circular(2),
                       ),
                       child: FractionallySizedBox(
                         alignment: Alignment.centerLeft,
                         widthFactor: progress,
                         child: Container(
                           decoration: BoxDecoration(
                               color: AppTheme.successColor,
                               borderRadius: BorderRadius.circular(2),
                               boxShadow: [
                                 BoxShadow(color: AppTheme.successColor.withOpacity(0.5), blurRadius: 6)
                               ]
                           ),
                         ),
                       ),
                     ),
                     const SizedBox(height: 8),
                     Text(
                       "Progress today: $doneCount / $total",
                       style: Theme.of(context).textTheme.bodySmall,
                     )
                   ]
                ],
              ),
            ),
          ),
        ),
        
        // Overlay
        if (_showOverlay)
          CompletionOverlay(
            onDismiss: () => setState(() => _showOverlay = false),
          ),
      ],
    );
  }
}
