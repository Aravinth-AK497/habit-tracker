import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_state.dart';
import '../../services/system_engine.dart';
import '../../widgets/level_bar.dart';
import '../../theme/app_theme.dart';

class StatusScreen extends StatelessWidget {
  const StatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final cycle = appState.activeCycle;
    final identity = appState.identity;
    
    // Default values if no cycle (should arguably show a "Setup Required" or similar, but simplified for now)
    final xp = cycle?.xp ?? 0;
    final failures = cycle?.failures ?? 0;

    return Container(
      decoration: AppTheme.mainGradient,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // SYSTEM STATUS
              Text(
                "SYSTEM STATUS",
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(letterSpacing: 1, color: Colors.white),
              ),
              const SizedBox(height: 12),

              Text(
                "Phase: ${appState.systemEngine.phaseName}",
                style: const TextStyle(fontSize: 18, color: AppTheme.accentColor, fontWeight: FontWeight.bold),
              ),
              // Level text is inside LevelBar now, but prompt had it separate too? 
              // "Text('Level: ${engine.level}')" was in prompt.
              // Logic check: (xp ~/ 70) + 1
              Text(
                 "Total XP: $xp", 
                 style: const TextStyle(color: Colors.white54, fontSize: 12)
              ),
              
              const SizedBox(height: 20),

              // LEVEL BAR
              LevelBar(xp: xp),

              const SizedBox(height: 24),

              // METRICS
              Text(
                "Failures this cycle: $failures / 3",
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
              const SizedBox(height: 8),

              const Divider(height: 30, color: Colors.white24),

              // SYSTEM MESSAGE
              Text(
                "SYSTEM MESSAGE",
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(letterSpacing: 1, color: Colors.white),
              ),
              const SizedBox(height: 8),
              Text(
                failures == 0
                    ? "System stable."
                    : "Failure detected. Maintain discipline.",
                style: const TextStyle(color: Colors.white70),
              ),
              
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}


