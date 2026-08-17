import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rise_up/core/database/hive_service.dart';
import 'package:rise_up/core/models/goal_model.dart';
import 'package:rise_up/main.dart';
import 'package:rise_up/screens/goal_detail/goal_detail_screen.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

class _MockPathProviderPlatform extends PathProviderPlatform {
  @override
  Future<String?> getApplicationDocumentsPath() async => 'C:/temp/life_countdown_docs';

  @override
  Future<String?> getTemporaryPath() async => 'C:/temp/life_countdown_tmp';

  @override
  Future<String?> getApplicationSupportPath() async => 'C:/temp/life_countdown_support';

  @override
  Future<String?> getLibraryPath() async => 'C:/temp/life_countdown_library';

  @override
  Future<String?> getDownloadsPath() async => 'C:/temp/life_countdown_downloads';

  @override
  Future<String?> getApplicationCachePath() async => 'C:/temp/life_countdown_cache';

  @override
  Future<List<String>?> getExternalStoragePaths({StorageDirectory? type}) async => ['C:/temp'];

  @override
  Future<String?> getExternalStoragePath() async => 'C:/temp';

  @override
  Future<List<String>?> getExternalCachePaths() async => ['C:/temp/cache'];
}

void main() {
  late Directory testHiveDir;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    PathProviderPlatform.instance = _MockPathProviderPlatform();
    testHiveDir = await Directory.systemTemp.createTemp('rise_up_hive_test_');
    await HiveService.closeAll();
    await HiveService.init(path: testHiveDir.path);
    await HiveService.goalsBox.clear();
  });

  tearDown(() async {
    await HiveService.closeAll();
    if (testHiveDir.existsSync()) {
      await testHiveDir.delete(recursive: true);
    }
  });

  testWidgets('app launches with dashboard', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: LifeCountdownApp()),
    );
    await tester.pumpAndSettle();

    expect(find.text('RiseUp'), findsOneWidget);
  });

  testWidgets('goal detail screen renders for an existing goal', (
    tester,
  ) async {
    final goal = GoalModel(
      id: 'goal-1',
      title: 'Run a marathon',
      startDate: DateTime.now().subtract(const Duration(days: 5)),
      endDate: DateTime.now().add(const Duration(days: 25)),
      createdAt: DateTime.now(),
    );
    await HiveService.goalsBox.put(goal.id, goal);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: GoalDetailScreen(goalId: goal.id)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Run a marathon'), findsOneWidget);
    expect(find.text('Reflection Journal'), findsOneWidget);
  });
}
