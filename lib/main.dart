import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/database/hive_service.dart';
import 'core/providers/settings_provider.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService.init();
  runApp(const ProviderScope(child: LifeCountdownApp()));
}

class LifeCountdownApp extends ConsumerWidget {
  const LifeCountdownApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return MaterialApp(
      title: 'RiseUp',
      debugShowCheckedModeBanner: false,
      themeMode: settings.themeMode.toThemeMode(),
      theme: AppTheme.buildTheme(
        brightness: Brightness.light,
        seedColor: settings.seedColor,
      ),
      darkTheme: AppTheme.buildTheme(
        brightness: Brightness.dark,
        seedColor: settings.seedColor,
      ),
      home: const DashboardScreen(),
    );
  }
}
