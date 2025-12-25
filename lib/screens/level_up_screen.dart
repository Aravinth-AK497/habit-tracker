import 'package:flutter/material.dart';
import '../models/identity.dart';
import '../theme/app_theme.dart';

class LevelUpScreen extends StatelessWidget {
  final AwakeningPhase newPhase;
  final VoidCallback onContinue;

  const LevelUpScreen({
    super.key,
    required this.newPhase,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.black,
            border: Border.all(
              color: AppTheme.accentColor,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: AppTheme.accentColor.withOpacity(0.4),
                blurRadius: 40,
                spreadRadius: 2,
              )
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "STATUS UPDATED",
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: AppTheme.accentColor,
                  letterSpacing: 2.0,
                ),
              ),
              const SizedBox(height: 32),
              Text(
                "Discipline increased.",
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              Text(
                "PHASE: ${newPhase.label}",
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  color: Colors.white,
                  shadows: [
                    const Shadow(
                      color: AppTheme.accentColor,
                      blurRadius: 10,
                    )
                  ],
                ),
              ),
              const SizedBox(height: 48),
              
              GestureDetector(
                onTap: onContinue,
                child: Container(
                   padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                   decoration: BoxDecoration(
                     border: Border.all(color: Colors.white30),
                   ),
                   child: Text(
                     "DONE",
                     style: Theme.of(context).textTheme.bodyLarge,
                   ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
