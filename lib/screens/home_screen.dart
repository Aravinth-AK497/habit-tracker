import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import 'daily_quests_screen.dart';
import 'status_screen.dart';
import 'settings_screen.dart';

import 'package:hive/hive.dart';
import 'system_dialog_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  int _currentIndex = 0;
  
  final List<Widget> _screens = const [
    DailyQuestsScreen(),
    StatusScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    
    // Initial check
    WidgetsBinding.instance.addPostFrameCallback((_) async {
       final appState = Provider.of<AppState>(context, listen: false);
       appState.checkDayLogic();
       
       // Trigger Dialog if needed (check Engine log or failures)
       // Logic: If failure happened recently (e.g., today's evaluation was a failure).
       // We can check `appState.systemEngine.failuresThisCycle` vs stored or just check logs.
       // Better: AppState exposes `needsReflection`?
       // For now, simplistic: if failures > 0 and 'lastLog' is system-style failure, push dialog?
       // Simplest: Check if last log is a penalty log.
       final box = Hive.box('system_logs');
       if (box.isNotEmpty) {
         final lastLog = box.getAt(box.length - 1) as Map;
         // If last log was SYSTEM and recent (today), show dialog
         final date = DateTime.tryParse(lastLog['date']);
         if (date != null && _isToday(date) && lastLog['type'] != 'user') {
            // It's a fresh system message. Force open dialog.
             if (mounted) {
               Navigator.push(
                 context, 
                 MaterialPageRoute(builder: (_) => SystemDialogScreen())
               );
             }
         }
       }
    });
  }
  
  bool _isToday(DateTime d) {
    final now = DateTime.now();
    return d.year == now.year && d.month == now.month && d.day == now.day;
  }
  
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // App came to foreground. Verify day status.
      Provider.of<AppState>(context, listen: false).checkDayLogic();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
       body: _screens[_currentIndex],
       bottomNavigationBar: BottomNavigationBar(
         currentIndex: _currentIndex,
         onTap: (index) => setState(() => _currentIndex = index),
         backgroundColor: Colors.black, // Darkest at bottom
         selectedItemColor: AppTheme.accentColor,
         unselectedItemColor: Colors.grey[700],
         showSelectedLabels: false,
         showUnselectedLabels: false,
         items: const [
           BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
           BottomNavigationBarItem(icon: Icon(Icons.shield), label: "Status"), // Sword or Shield for generic status
           BottomNavigationBarItem(icon: Icon(Icons.settings), label: "Settings"),
         ],
       ),
    );
  }
}
