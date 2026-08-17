import 'dart:io';

import 'package:hive_flutter/hive_flutter.dart';
import '../models/goal_model.dart';

/// Centralizes all Hive initialization and box access so that no other
/// part of the app needs to know box names or adapter registration order.
class HiveService {
  HiveService._();

  static const String goalsBoxName = 'goals_box';

  static late Box<GoalModel> _goalsBox;
  static bool _isInitialized = false;

  static bool get isInitialized => _isInitialized;

  static Box<GoalModel> get goalsBox {
    if (!_isInitialized) {
      throw StateError('HiveService is not initialized. Call HiveService.init() first.');
    }
    return _goalsBox;
  }

  /// Must be called once, before runApp(), typically in main.dart.
  static Future<void> init({String? path}) async {
    if (_isInitialized && _goalsBox.isOpen) return;

    if (_isInitialized) {
      try {
        await _goalsBox.close();
      } catch (_) {}
      _isInitialized = false;
    }

    if (path != null && path.isNotEmpty) {
      final directory = Directory(path);
      if (!directory.existsSync()) {
        directory.createSync(recursive: true);
      }
      Hive.init(path);
    } else {
      await Hive.initFlutter();
    }

    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(GoalModelAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(GoalPriorityAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(TaskModelAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(JournalEntryAdapter());
    }

    try {
      _goalsBox = await Hive.openBox<GoalModel>(goalsBoxName);
    } on PathAccessException catch (_) {
      try {
        await Hive.deleteBoxFromDisk(goalsBoxName);
      } catch (_) {}
      await Future<void>.delayed(const Duration(milliseconds: 100));
      _goalsBox = await Hive.openBox<GoalModel>(goalsBoxName);
    }

    _isInitialized = true;
  }

  static Future<void> closeAll() async {
    if (_isInitialized) {
      try {
        if (_goalsBox.isOpen) {
          await _goalsBox.close();
        }
      } catch (_) {}
      await Hive.close();
      _isInitialized = false;
    }
  }
}
