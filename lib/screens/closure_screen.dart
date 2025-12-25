import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ClosureScreen extends StatelessWidget {
  const ClosureScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.95), // Very dim
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Did you show up today?",
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                 const SizedBox(height: 60),
                 
                 // Yes Button
                 GestureDetector(
                   onTap: () {
                     // TODO: Log success and close app / reset for tomorrow
                     Navigator.of(context).pop();
                   },
                   child: Container(
                     width: double.infinity,
                     padding: const EdgeInsets.symmetric(vertical: 16),
                     decoration: BoxDecoration(
                       color: AppTheme.accentColor.withOpacity(0.1),
                       borderRadius: BorderRadius.circular(12),
                       border: Border.all(color: AppTheme.accentColor.withOpacity(0.5)),
                     ),
                     child: Center(
                       child: Text(
                         "YES",
                         style: Theme.of(context).textTheme.labelLarge,
                       ),
                     ),
                   ),
                 ),
                 
                 const SizedBox(height: 24),
                 
                 // Not Today Button
                 GestureDetector(
                   onTap: () {
                     // TODO: Log neutral/missed and close
                     Navigator.of(context).pop();
                   },
                    child: Container(
                     width: double.infinity,
                     padding: const EdgeInsets.symmetric(vertical: 16),
                     decoration: BoxDecoration(
                       color: Colors.transparent,
                       borderRadius: BorderRadius.circular(12),
                       border: Border.all(color: Colors.white.withOpacity(0.1)),
                     ),
                     child: Center(
                       child: Text(
                         "NOT TODAY",
                         style: Theme.of(context).textTheme.bodyMedium,
                       ),
                     ),
                   ),
                 ),
                 
                 const SizedBox(height: 32),
                 Text(
                   "No guilt. Just truth.",
                   style: TextStyle(
                     color: Colors.white.withOpacity(0.3),
                     fontSize: 12,
                   ),
                 ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
