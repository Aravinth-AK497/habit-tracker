import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import 'setup_habits_screen.dart';

class SetupDurationScreen extends StatefulWidget {
  const SetupDurationScreen({super.key});

  @override
  State<SetupDurationScreen> createState() => _SetupDurationScreenState();
}

class _SetupDurationScreenState extends State<SetupDurationScreen> {
  int _selectedDuration = 21;

  void _onNext() {
    Navigator.of(context).push(
       MaterialPageRoute(
         builder: (_) => SetupHabitsScreen(duration: _selectedDuration),
       ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                "SYSTEM INITIALIZATION",
                style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              Text(
                "Define Commitment",
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.white),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const Text(
                "No 'I'll start Monday'.\nIf you delay, you already lost.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white54, height: 1.5),
              ),
              const SizedBox(height: 60),

              _buildOption(21, "21 Days", "Standard reset"),
              const SizedBox(height: 16),
              _buildOption(30, "30 Days", "Strong foundation"),
              const SizedBox(height: 16),
              _buildOption(60, "60 Days", "Maximum intensity"),

              const Spacer(),
              
               GestureDetector(
                 onTap: _onNext,
                 child: Container(
                   padding: const EdgeInsets.symmetric(vertical: 16),
                   decoration: BoxDecoration(
                     color: AppTheme.accentColor,
                     borderRadius: BorderRadius.circular(8),
                   ),
                   child: const Center(
                     child: Text(
                       "CONTINUE",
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

  Widget _buildOption(int days, String label, String sub) {
    final isSelected = _selectedDuration == days;
    return GestureDetector(
      onTap: () => setState(() => _selectedDuration = days),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white.withOpacity(0.1) : Colors.transparent,
          border: Border.all(
            color: isSelected ? AppTheme.accentColor : Colors.white24,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  sub,
                  style: const TextStyle(color: Colors.white54, fontSize: 13),
                ),
              ],
            ),
            const Spacer(),
            if (isSelected) 
              const Icon(Icons.check_circle, color: AppTheme.accentColor),
          ],
        ),
      ),
    );
  }
}
