import 'package:flutter/material.dart';

class LevelBar extends StatelessWidget {
  final int xp;

  const LevelBar({super.key, required this.xp});

  @override
  Widget build(BuildContext context) {
    final currentLevel = (xp ~/ 70) + 1;
    final xpInLevel = xp % 70;
    final progress = xpInLevel / 70.0; // Ensure double division

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Level $currentLevel",
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: progress,
          minHeight: 8,
          backgroundColor: Colors.white12,
          valueColor:
              const AlwaysStoppedAnimation<Color>(Colors.deepPurpleAccent),
        ),
        const SizedBox(height: 4),
        Text(
          "$xpInLevel / 70 XP",
          style: const TextStyle(fontSize: 12, color: Colors.white70),
        ),
      ],
    );
  }
}
