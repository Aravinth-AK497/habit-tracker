import 'package:flutter/material.dart';
import '../models/quest.dart';
import '../theme/app_theme.dart';

class QuestTile extends StatelessWidget {
  final Quest quest;
  final VoidCallback onTap;

  const QuestTile({
    super.key,
    required this.quest,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // If completed: reduced opacity, green glow
    // If active: normal opacity, white/purple glow
    final isCompleted = quest.isCompleted;
    
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(isCompleted ? 0.05 : 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isCompleted 
                ? AppTheme.successColor.withOpacity(0.3) 
                : Colors.white.withOpacity(0.1),
            width: 1,
          ),
          boxShadow: [
             if (isCompleted)
              BoxShadow(
                color: AppTheme.successColor.withOpacity(0.1),
                blurRadius: 10,
                spreadRadius: 1,
              ),
          ],
        ),
        child: Row(
          children: [
             // Checkbox Area
             AnimatedContainer(
               duration: const Duration(milliseconds: 300),
               height: 24,
               width: 24,
               decoration: BoxDecoration(
                 shape: BoxShape.circle,
                 color: isCompleted ? AppTheme.successColor : Colors.transparent,
                 border: Border.all(
                   color: isCompleted ? AppTheme.successColor : Colors.white.withOpacity(0.5),
                   width: 2,
                 ),
                 boxShadow: [
                   if (!isCompleted)
                     BoxShadow(
                       color: AppTheme.accentColor.withOpacity(0.2),
                       blurRadius: 8,
                       spreadRadius: 2,
                     )
                 ]
               ),
               child: isCompleted 
                   ? const Icon(Icons.check, size: 16, color: Colors.black)
                   : null,
             ),
             const SizedBox(width: 16),
             // Text
             Expanded(
               child: Text(
                 quest.title,
                 style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                   decoration: isCompleted ? TextDecoration.lineThrough : null,
                   color: isCompleted ? AppTheme.textSecondary : AppTheme.textPrimary,
                 ),
               ),
             ),
          ],
        ),
      ),
    );
  }
}
