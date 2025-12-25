import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/quest.dart';
import '../../providers/app_state.dart';
import '../../theme/app_theme.dart';
import 'setup_contract_screen.dart';

class SetupHabitsScreen extends StatefulWidget {
  final int duration;
  const SetupHabitsScreen({super.key, required this.duration});

  @override
  State<SetupHabitsScreen> createState() => _SetupHabitsScreenState();
}

class _SetupHabitsScreenState extends State<SetupHabitsScreen> {
  final List<Quest> _tempQuests = [];
  final TextEditingController _nameController = TextEditingController();
  
  // Basic frequency setup (simplified)
  bool _isDaily = true;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _addQuest() {
    if (_nameController.text.trim().isEmpty) return; // Added trim
    if (_tempQuests.length >= 20) return;

    setState(() {
      _tempQuests.add(Quest(
        id: DateTime.now().millisecondsSinceEpoch.toString(), // Simple ID
        title: _nameController.text.trim(),
        frequency: _isDaily ? [] : [1,2,3,4,5,6], // Mock logic for 'Daily' vs others for now
      ));
      _nameController.clear();
      _isDaily = true; 
    });
  }
  
  void _removeQuest(int index) {
    setState(() {
      _tempQuests.removeAt(index);
    });
  }

  void _onContinue() {
    if (_tempQuests.isEmpty) return;
    
    // Create the Cycle in State but don't "activate" fully until contract?
    // Actually, AppState.startNewCycle resets everything. 
    // We should call it now or pass data to contract and call it there?
    // Let's call it NOW to stage it, and use a flag or just assume active.
    
    Provider.of<AppState>(context, listen: false).startNewCycle(
        widget.duration, 
        _tempQuests
    );

    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SetupContractScreen()),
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
                 "Step 2: Add Quests",
                 style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white),
               ),
               const SizedBox(height: 8),
               const Text(
                 "Max 20. Excel simplicity. No priorities.",
                 style: TextStyle(color: Colors.grey),
               ),
               const SizedBox(height: 24),
               
               // Input Area
               if (_tempQuests.length < 20) ...[
                 Container(
                   padding: const EdgeInsets.all(16),
                   decoration: BoxDecoration(
                     color: Colors.white.withOpacity(0.05),
                     borderRadius: BorderRadius.circular(8),
                   ),
                   child: Column(
                     children: [
                       TextField(
                         controller: _nameController,
                         style: const TextStyle(color: Colors.white),
                         decoration: const InputDecoration(
                           hintText: "Quest Name (e.g. Deep Focus)",
                           hintStyle: TextStyle(color: Colors.white30),
                           border: InputBorder.none,
                         ),
                       ),
                       const SizedBox(height: 12),
                       Row(
                         children: [
                           // Simple toggle for now
                           FilterChip(
                             label: const Text("Daily"),
                             selected: _isDaily,
                             onSelected: (val) => setState(() => _isDaily = true),
                             checkmarkColor: AppTheme.accentColor,
                           ),
                           const SizedBox(width: 8),
                           FilterChip(
                             label: const Text("Custom"), // Placeholder for complex logic
                             selected: !_isDaily,
                             onSelected: (val) => setState(() => _isDaily = false),
                           ),
                           const Spacer(),
                           IconButton(
                             onPressed: _addQuest, 
                             icon: const Icon(Icons.add_circle, color: AppTheme.accentColor, size: 32)
                           )
                         ],
                       )
                     ],
                   ),
                 ),
                 const SizedBox(height: 24),
               ],
               
               // List
               Expanded(
                 child: ListView.builder(
                   itemCount: _tempQuests.length,
                   itemBuilder: (ctx, i) {
                     final q = _tempQuests[i];
                     return Container(
                       margin: const EdgeInsets.only(bottom: 12),
                       padding: const EdgeInsets.all(16),
                       decoration: BoxDecoration(
                         border: Border.all(color: Colors.white24),
                         borderRadius: BorderRadius.circular(8),
                       ),
                       child: Row(
                         children: [
                           Text(q.title, style: const TextStyle(color: Colors.white)),
                           const Spacer(),
                           Text(
                             q.frequency.isEmpty ? "Daily" : "Custom", 
                             style: const TextStyle(color: Colors.grey, fontSize: 12)
                           ),
                           const SizedBox(width: 16),
                           GestureDetector(
                             onTap: () => _removeQuest(i),
                             child: const Icon(Icons.close, color: Colors.redAccent, size: 18),
                           )
                         ],
                       ),
                     );
                   },
                 ),
               ),
               
               ElevatedButton(
                 onPressed: _tempQuests.isEmpty ? null : _onContinue,
                 style: ElevatedButton.styleFrom(
                   backgroundColor: AppTheme.accentColor,
                   disabledBackgroundColor: Colors.grey.withOpacity(0.2),
                   padding: const EdgeInsets.symmetric(vertical: 16),
                 ),
                 child: const Text(
                   "LOCK PROTOCOL", 
                   style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)
                 ),
               ),
             ],
           ),
         ),
       ),
    );
  }
}
