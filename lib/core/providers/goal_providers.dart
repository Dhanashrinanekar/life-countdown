import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/goal_model.dart';
import '../repositories/goal_repository.dart';
import '../utils/countdown_utils.dart';

/// Singleton repository instance.
final goalRepositoryProvider = Provider<GoalRepository>((ref) {
  return GoalRepository();
});

/// Emits the current DateTime once per second. Every widget that needs a
/// live-updating countdown should `watch` this instead of running its own
/// Timer, so we only have a single ticking clock for the whole app.
final tickerProvider = StreamProvider<DateTime>((ref) {
  final controller = StreamController<DateTime>();
  final timer = Timer.periodic(const Duration(seconds: 1), (_) {
    controller.add(DateTime.now());
  });
  ref.onDispose(() {
    timer.cancel();
    controller.close();
  });
  return controller.stream;
});

/// Notifier that exposes the list of goals and mutates them through the
/// repository, notifying listeners (and thus rebuilding the UI/widgets)
/// on every change.
class GoalListNotifier extends StateNotifier<List<GoalModel>> {
  final GoalRepository _repository;

  GoalListNotifier(this._repository) : super(_repository.getAllGoals());

  void refresh() {
    state = _repository.getAllGoals();
  }

  Future<GoalModel> createGoal({
    required String title,
    String description = '',
    required DateTime startDate,
    required DateTime endDate,
    int themeColorValue = 0xFF6C63FF,
    String iconName = 'flag',
    String? coverImagePath,
    String category = 'General',
    GoalPriority priority = GoalPriority.medium,
    String motivationQuote = '',
    String notes = '',
  }) async {
    final goal = await _repository.createGoal(
      title: title,
      description: description,
      startDate: startDate,
      endDate: endDate,
      themeColorValue: themeColorValue,
      iconName: iconName,
      coverImagePath: coverImagePath,
      category: category,
      priority: priority,
      motivationQuote: motivationQuote,
      notes: notes,
    );
    refresh();
    return goal;
  }

  Future<void> updateGoal(GoalModel goal) async {
    await _repository.updateGoal(goal);
    refresh();
  }

  Future<void> deleteGoal(String id) async {
    await _repository.deleteGoal(id);
    refresh();
  }

  Future<void> archiveGoal(String id, {bool archived = true}) async {
    await _repository.archiveGoal(id, archived: archived);
    refresh();
  }

  Future<void> markGoalCompleted(String id, {bool completed = true}) async {
    await _repository.markGoalCompleted(id, completed: completed);
    refresh();
  }

  Future<void> addTask(String goalId, String title) async {
    await _repository.addTask(goalId, title);
    refresh();
  }

  Future<void> toggleTask(String goalId, String taskId) async {
    await _repository.toggleTaskCompletion(goalId, taskId);
    refresh();
  }

  Future<void> deleteTask(String goalId, String taskId) async {
    await _repository.deleteTask(goalId, taskId);
    refresh();
  }

  Future<void> editTask(String goalId, String taskId, String newTitle) async {
    await _repository.editTask(goalId, taskId, newTitle);
    refresh();
  }

  Future<void> duplicateTask(String goalId, String taskId) async {
    await _repository.duplicateTask(goalId, taskId);
    refresh();
  }

  Future<void> archiveTask(String goalId, String taskId,
      {bool archived = true}) async {
    await _repository.archiveTask(goalId, taskId, archived: archived);
    refresh();
  }

  Future<void> reorderTasks(String goalId, int oldIndex, int newIndex) async {
    await _repository.reorderTasks(goalId, oldIndex, newIndex);
    refresh();
  }

  Future<void> addJournalEntry(String goalId, String content) async {
    await _repository.addJournalEntry(goalId, content);
    refresh();
  }

  Future<void> deleteJournalEntry(String goalId, String entryId) async {
    await _repository.deleteJournalEntry(goalId, entryId);
    refresh();
  }

  Future<void> addExpense(
    String goalId, {
    required double amount,
    required DateTime date,
    required String category,
    String note = '',
  }) async {
    await _repository.addExpense(
      goalId,
      amount: amount,
      date: date,
      category: category,
      note: note,
    );
    refresh();
  }

  Future<void> deleteExpense(String goalId, String expenseId) async {
    await _repository.deleteExpense(goalId, expenseId);
    refresh();
  }

  Future<void> addTimetableEntry(
    String goalId, {
    required String day,
    required String title,
    required String startTime,
    required String endTime,
    String note = '',
  }) async {
    await _repository.addTimetableEntry(
      goalId,
      day: day,
      title: title,
      startTime: startTime,
      endTime: endTime,
      note: note,
    );
    refresh();
  }

  Future<void> deleteTimetableEntry(String goalId, String timetableId) async {
    await _repository.deleteTimetableEntry(goalId, timetableId);
    refresh();
  }
}

final goalListProvider =
    StateNotifierProvider<GoalListNotifier, List<GoalModel>>((ref) {
  return GoalListNotifier(ref.watch(goalRepositoryProvider));
});

final activeGoalsProvider = Provider<List<GoalModel>>((ref) {
  return ref
      .watch(goalListProvider)
      .where((g) => !g.isArchived && !g.isCompleted)
      .toList();
});

final searchQueryProvider = StateProvider<String>((ref) => '');

final searchResultsProvider = Provider<List<GoalModel>>((ref) {
  final query = ref.watch(searchQueryProvider);
  final repo = ref.watch(goalRepositoryProvider);
  ref.watch(goalListProvider); // rebuild search results when data changes
  return repo.search(query);
});

/// Derived, live-updating stats for a single goal. Re-evaluates every time
/// the ticker fires, so any widget watching this rebuilds once per second
/// with fresh countdown numbers.
class GoalLiveStats {
  final CountdownBreakdown countdown;
  final double elapsedPercentage;
  final double remainingPercentage;
  final Duration todayRemaining;
  final double todayRemainingPercentage;
  final int completedTasksToday;
  final int totalTasksToday;

  const GoalLiveStats({
    required this.countdown,
    required this.elapsedPercentage,
    required this.remainingPercentage,
    required this.todayRemaining,
    required this.todayRemainingPercentage,
    required this.completedTasksToday,
    required this.totalTasksToday,
  });
}

final goalLiveStatsProvider =
    Provider.family<GoalLiveStats, String>((ref, goalId) {
  ref.watch(tickerProvider); // triggers rebuild every second
  final goals = ref.watch(goalListProvider);
  final goal = goals.firstWhere(
    (g) => g.id == goalId,
    orElse: () => throw GoalNotFoundException(goalId),
  );

  final activeTasks = goal.tasks.where((t) => !t.isArchived).toList();

  return GoalLiveStats(
    countdown: CountdownUtils.breakdown(goal.endDate),
    elapsedPercentage: CountdownUtils.elapsedPercentage(
        start: goal.startDate, end: goal.endDate),
    remainingPercentage: CountdownUtils.remainingPercentage(
        start: goal.startDate, end: goal.endDate),
    todayRemaining: CountdownUtils.timeRemainingToday(),
    todayRemainingPercentage: CountdownUtils.todayRemainingPercentage(),
    completedTasksToday: activeTasks.where((t) => t.isCompleted).length,
    totalTasksToday: activeTasks.length,
  );
});
