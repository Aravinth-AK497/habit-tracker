import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/app_state.dart';
import 'screens/awakening_screen.dart';
import 'theme/app_theme.dart';

import 'package:hive_flutter/hive_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('system');
  await Hive.openBox('system_logs');
  
  runApp(
    ChangeNotifierProvider(
      create: (context) => AppState(),
      child: const GlobalApp(),
    ),
  );
}

class GlobalApp extends StatelessWidget {
  const GlobalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Awakening',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const AwakeningScreen(), // Always starts here for now, logic can skip later
    );
  }
}
