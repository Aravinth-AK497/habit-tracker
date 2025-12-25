import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_state.dart';
import '../../theme/app_theme.dart';
import '../../screens/home_screen.dart';

class SetupContractScreen extends StatelessWidget {
  const SetupContractScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
             mainAxisAlignment: MainAxisAlignment.center,
             children: [
               const Icon(Icons.gavel, color: Colors.white24, size: 48),
               const SizedBox(height: 32),
               Text(
                 "SYSTEM CONTRACT",
                 style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                   letterSpacing: 2,
                   color: Colors.white,
                 ),
               ),
               const SizedBox(height: 48),
               Container(
                 padding: const EdgeInsets.all(24),
                 decoration: BoxDecoration(
                   color: Colors.white.withOpacity(0.05),
                   border: Border.all(color: Colors.redAccent.withOpacity(0.3)),
                   borderRadius: BorderRadius.circular(12),
                 ),
                 child: Column(
                   children: [
                     const Text(
                       "You are committing to this cycle.",
                       textAlign: TextAlign.center,
                       style: TextStyle(fontSize: 16, color: Colors.white),
                     ),
                     const SizedBox(height: 16),
                     const Text(
                       "Habits cannot be edited.\nFailure triggers penalties.\nPhase resets to Dormant.",
                       textAlign: TextAlign.center,
                       style: TextStyle(fontSize: 14, color: Colors.white54, height: 1.5),
                     ),
                   ],
                 ),
               ),
               const Spacer(),
               GestureDetector(
                 onTap: () {
                    // Logic handled in previous screen, this just confirms route
                    // Ideally we pass data here to confirm, but effectively
                    // AppState should already be pre-staged or we trigger the final save here
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const HomeScreen()),
                      (route) => false,
                    );
                 },
                 child: Container(
                   width: double.infinity,
                   padding: const EdgeInsets.symmetric(vertical: 16),
                   decoration: BoxDecoration(
                     color: AppTheme.accentColor,
                     borderRadius: BorderRadius.circular(8),
                     boxShadow: [
                       BoxShadow(
                         color: AppTheme.accentColor.withOpacity(0.4),
                         blurRadius: 20,
                       )
                     ],
                   ),
                   child: const Center(
                     child: Text(
                       "I ACCEPT THE CONTRACT",
                       style: TextStyle(
                         color: Colors.black,
                         fontWeight: FontWeight.bold,
                         letterSpacing: 1,
                       ),
                     ),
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
