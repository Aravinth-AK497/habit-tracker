import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppTheme.mainGradient,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text("SETTINGS", style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 40),
            
            _buildSettingsItem(context, "View Protocol", Icons.list_alt, () {
              // Show Quest List (Read Only)
              final quests = Provider.of<AppState>(context, listen: false).quests;
              showDialog(
                context: context, 
                builder: (ctx) => AlertDialog(
                  backgroundColor: Colors.grey[900],
                  title: const Text("Active Protocol", style: TextStyle(color: Colors.white)),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: quests.map((q) => ListTile(
                      title: Text(q.title, style: const TextStyle(color: Colors.white70)),
                      subtitle: Text(q.frequency.isEmpty ? "Daily" : "Custom", style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                    )).toList(),
                  ),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("CLOSE", style: TextStyle(color: AppTheme.accentColor)))
                  ],
                )
              );
            }),
            
            _buildSettingsItem(context, "Notification Times", Icons.access_time, () {
               ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("System enforces 05:00 AM. Discipline required.")));
            }),
            
            _buildSettingsItem(context, "About Awakening", Icons.info_outline, () {
               showDialog(
                 context: context,
                 builder: (ctx) => AlertDialog(
                   backgroundColor: Colors.grey[900],
                   title: const Text("Awakening v1.0", style: TextStyle(color: Colors.white)),
                   content: const Text("A behavior enforcement engine.\nNot a motivational tool.", style: TextStyle(color: Colors.white54)),
                   actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("ACKNOWLEDGE", style: TextStyle(color: AppTheme.accentColor)))
                   ],
                 )
               );
            }),
            
            const SizedBox(height: 40),
            _buildSettingsItem(
              context, 
              "Reset Identity", 
              Icons.warning_amber_rounded, 
              () {
                 showDialog(
                   context: context,
                   builder: (ctx) => AlertDialog(
                     backgroundColor: Colors.black,
                     title: const Text("CRITICAL WARNING", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                     content: const Text(
                       "This will wipe all progress, XP, and history.\nThis action cannot be undone.\n\nAre you sure you want to suffer this loss?",
                       style: TextStyle(color: Colors.white70)
                     ),
                     actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("CANCEL", style: TextStyle(color: Colors.white))),
                        TextButton(onPressed: () {
                           Navigator.pop(ctx);
                           Provider.of<AppState>(context, listen: false).resetSystem();
                           // Restart app flow usually happens via Provider update (AwakeningScreen check)
                           // Or we can pushReplacement to AwakeningScreen
                           Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
                        }, child: const Text("WIPE DATA", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold))),
                     ],
                   )
                 );
              },
              isDestructive: true
            ),
            

          ],
        ),
      ),
    );
  }

  Widget _buildSettingsItem(BuildContext context, String title, IconData icon, VoidCallback onTap, {bool isDestructive = false}) {
    return ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: isDestructive ? Colors.redAccent : Colors.white70),
      title: Text(
        title,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
          color: isDestructive ? Colors.redAccent : AppTheme.textPrimary,
        ),
      ),
      trailing: const Icon(Icons.chevron_right, color: Colors.white24),
    );
  }
}
