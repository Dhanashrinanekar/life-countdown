import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/database/hive_service.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService.init();
  runApp(const ProviderScope(child: LifeCountdownApp()));
}

class LifeCountdownApp extends StatelessWidget {
  const LifeCountdownApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Life Countdown',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: AppTheme.buildTheme(
        brightness: Brightness.light,
        seedColor: AppTheme.accentPresets['Indigo']!,
      ),
      darkTheme: AppTheme.buildTheme(
        brightness: Brightness.dark,
        seedColor: AppTheme.accentPresets['Indigo']!,
      ),
      home: const DashboardScreen(),
    );
  }
}
