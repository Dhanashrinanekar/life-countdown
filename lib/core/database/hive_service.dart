import 'package:hive_flutter/hive_flutter.dart';
import '../models/goal_model.dart';

/// Centralizes all Hive initialization and box access so that no other
/// part of the app needs to know box names or adapter registration order.
class HiveService {
  HiveService._();

  static const String goalsBoxName = 'goals_box';

  static late Box<GoalModel> _goalsBox;

  static Box<GoalModel> get goalsBox => _goalsBox;

  /// Must be called once, before runApp(), typically in main.dart.
  static Future<void> init() async {
    await Hive.initFlutter();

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

    _goalsBox = await Hive.openBox<GoalModel>(goalsBoxName);
  }

  static Future<void> closeAll() async {
    await Hive.close();
  }
}
