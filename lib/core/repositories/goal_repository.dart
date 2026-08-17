import 'package:uuid/uuid.dart';
import '../database/hive_service.dart';
import '../models/goal_model.dart';

/// Thrown when a repository operation targets a goal that doesn't exist.
class GoalNotFoundException implements Exception {
  final String goalId;
  GoalNotFoundException(this.goalId);

  @override
  String toString() => 'GoalNotFoundException: no goal with id "$goalId"';
}

/// Repository pattern implementation for Goal CRUD, decoupling the rest of
/// the app (providers, UI) from Hive specifics.
class GoalRepository {
  final Uuid _uuid = const Uuid();

  List<GoalModel> getAllGoals() {
    if (!HiveService.isInitialized) {
      return [];
    }
    return HiveService.goalsBox.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  List<GoalModel> getActiveGoals() {
    return getAllGoals()
        .where((g) => !g.isArchived && !g.isCompleted)
        .toList();
  }

  GoalModel? getGoalById(String id) {
    if (!HiveService.isInitialized) {
      return null;
    }
    try {
      return HiveService.goalsBox.values.firstWhere((g) => g.id == id);
    } catch (_) {
      return null;
    }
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
    if (!HiveService.isInitialized) {
      throw StateError('Hive is not initialized');
    }
    if (title.trim().isEmpty) {
      throw ArgumentError('Goal title cannot be empty');
    }
    if (!endDate.isAfter(startDate)) {
      throw ArgumentError('endDate must be after startDate');
    }

    final goal = GoalModel(
      id: _uuid.v4(),
      title: title.trim(),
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
      createdAt: DateTime.now(),
    );

    await HiveService.goalsBox.put(goal.id, goal);
    return goal;
  }

  Future<void> updateGoal(GoalModel goal) async {
    if (!HiveService.isInitialized) {
      throw StateError('Hive is not initialized');
    }
    if (!HiveService.goalsBox.containsKey(goal.id)) {
      throw GoalNotFoundException(goal.id);
    }
    await HiveService.goalsBox.put(goal.id, goal);
  }

  Future<void> deleteGoal(String id) async {
    if (!HiveService.isInitialized) {
      throw StateError('Hive is not initialized');
    }
    if (!HiveService.goalsBox.containsKey(id)) {
      throw GoalNotFoundException(id);
    }
    await HiveService.goalsBox.delete(id);
  }

  Future<void> archiveGoal(String id, {bool archived = true}) async {
    final goal = getGoalById(id);
    if (goal == null) throw GoalNotFoundException(id);
    goal.isArchived = archived;
    await goal.save();
  }

  Future<void> markGoalCompleted(String id, {bool completed = true}) async {
    final goal = getGoalById(id);
    if (goal == null) throw GoalNotFoundException(id);
    goal.isCompleted = completed;
    await goal.save();
  }

  // ---------------------------------------------------------------------
  // Task operations
  // ---------------------------------------------------------------------

  Future<TaskModel> addTask(String goalId, String title) async {
    final goal = getGoalById(goalId);
    if (goal == null) throw GoalNotFoundException(goalId);

    final task = TaskModel(
      id: _uuid.v4(),
      title: title.trim(),
      createdAt: DateTime.now(),
      sortOrder: goal.tasks.length,
    );
    goal.tasks.add(task);
    await goal.save();
    return task;
  }

  Future<void> toggleTaskCompletion(String goalId, String taskId) async {
    final goal = getGoalById(goalId);
    if (goal == null) throw GoalNotFoundException(goalId);

    final index = goal.tasks.indexWhere((t) => t.id == taskId);
    if (index == -1) return;

    final task = goal.tasks[index];
    final nowCompleted = !task.isCompleted;
    goal.tasks[index] = task.copyWith(
      isCompleted: nowCompleted,
      completedAt: nowCompleted ? DateTime.now() : null,
    );

    _updateStreakIfFullyComplete(goal);
    await goal.save();
  }

  Future<void> deleteTask(String goalId, String taskId) async {
    final goal = getGoalById(goalId);
    if (goal == null) throw GoalNotFoundException(goalId);
    goal.tasks.removeWhere((t) => t.id == taskId);
    await goal.save();
  }

  Future<void> editTask(String goalId, String taskId, String newTitle) async {
    final goal = getGoalById(goalId);
    if (goal == null) throw GoalNotFoundException(goalId);
    final index = goal.tasks.indexWhere((t) => t.id == taskId);
    if (index == -1) return;
    goal.tasks[index] = goal.tasks[index].copyWith(title: newTitle.trim());
    await goal.save();
  }

  Future<void> duplicateTask(String goalId, String taskId) async {
    final goal = getGoalById(goalId);
    if (goal == null) throw GoalNotFoundException(goalId);
    final original = goal.tasks.firstWhere((t) => t.id == taskId);
    final copy = TaskModel(
      id: _uuid.v4(),
      title: '${original.title} (copy)',
      createdAt: DateTime.now(),
      sortOrder: goal.tasks.length,
    );
    goal.tasks.add(copy);
    await goal.save();
  }

  Future<void> archiveTask(String goalId, String taskId,
      {bool archived = true}) async {
    final goal = getGoalById(goalId);
    if (goal == null) throw GoalNotFoundException(goalId);
    final index = goal.tasks.indexWhere((t) => t.id == taskId);
    if (index == -1) return;
    goal.tasks[index] = goal.tasks[index].copyWith(isArchived: archived);
    await goal.save();
  }

  Future<void> reorderTasks(
      String goalId, int oldIndex, int newIndex) async {
    final goal = getGoalById(goalId);
    if (goal == null) throw GoalNotFoundException(goalId);

    var targetIndex = newIndex;
    if (oldIndex < newIndex) targetIndex -= 1;

    final task = goal.tasks.removeAt(oldIndex);
    goal.tasks.insert(targetIndex, task);

    for (var i = 0; i < goal.tasks.length; i++) {
      goal.tasks[i] = goal.tasks[i].copyWith(sortOrder: i);
    }
    await goal.save();
  }

  /// Streak logic: if all non-archived tasks for today are complete and the
  /// streak hasn't already been credited today, bump current/longest streak.
  void _updateStreakIfFullyComplete(GoalModel goal) {
    final activeTasks = goal.tasks.where((t) => !t.isArchived).toList();
    if (activeTasks.isEmpty) return;

    final allComplete = activeTasks.every((t) => t.isCompleted);
    final today = DateTime.now();
    final todayDateOnly = DateTime(today.year, today.month, today.day);

    if (!allComplete) return;

    final lastDateOnly = goal.lastStreakDate != null
        ? DateTime(goal.lastStreakDate!.year, goal.lastStreakDate!.month,
            goal.lastStreakDate!.day)
        : null;

    if (lastDateOnly == todayDateOnly) return; // already credited today

    final wasYesterday = lastDateOnly != null &&
        todayDateOnly.difference(lastDateOnly).inDays == 1;

    goal.currentStreak = wasYesterday ? goal.currentStreak + 1 : 1;
    goal.longestStreak =
        goal.currentStreak > goal.longestStreak ? goal.currentStreak : goal.longestStreak;
    goal.lastStreakDate = todayDateOnly;
  }

  // ---------------------------------------------------------------------
  // Journal operations
  // ---------------------------------------------------------------------

  Future<JournalEntry> addJournalEntry(String goalId, String content) async {
    final goal = getGoalById(goalId);
    if (goal == null) throw GoalNotFoundException(goalId);

    final entry = JournalEntry(
      id: _uuid.v4(),
      date: DateTime.now(),
      content: content.trim(),
      createdAt: DateTime.now(),
    );
    goal.journalEntries.add(entry);
    await goal.save();
    return entry;
  }

  Future<void> deleteJournalEntry(String goalId, String entryId) async {
    final goal = getGoalById(goalId);
    if (goal == null) throw GoalNotFoundException(goalId);
    goal.journalEntries.removeWhere((e) => e.id == entryId);
    await goal.save();
  }

  Future<void> addExpense(
    String goalId, {
    required double amount,
    required DateTime date,
    required String category,
    String note = '',
  }) async {
    final goal = getGoalById(goalId);
    if (goal == null) throw GoalNotFoundException(goalId);

    final expense = ExpenseEntry(
      id: _uuid.v4(),
      amount: amount,
      date: date,
      category: category.trim().isEmpty ? 'General' : category.trim(),
      note: note.trim(),
    );
    goal.expenses.add(expense);
    await goal.save();
  }

  Future<void> deleteExpense(String goalId, String expenseId) async {
    final goal = getGoalById(goalId);
    if (goal == null) throw GoalNotFoundException(goalId);
    goal.expenses.removeWhere((e) => e.id == expenseId);
    await goal.save();
  }

  Future<void> addTimetableEntry(
    String goalId, {
    required String day,
    required String title,
    required String startTime,
    required String endTime,
    String note = '',
  }) async {
    final goal = getGoalById(goalId);
    if (goal == null) throw GoalNotFoundException(goalId);

    final entry = TimetableEntry(
      id: _uuid.v4(),
      day: day,
      title: title.trim(),
      startTime: startTime,
      endTime: endTime,
      note: note.trim(),
    );
    goal.timetable.add(entry);
    await goal.save();
  }

  Future<void> deleteTimetableEntry(String goalId, String timetableId) async {
    final goal = getGoalById(goalId);
    if (goal == null) throw GoalNotFoundException(goalId);
    goal.timetable.removeWhere((e) => e.id == timetableId);
    await goal.save();
  }

  // ---------------------------------------------------------------------
  // Search
  // ---------------------------------------------------------------------

  List<GoalModel> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return [];
    return getAllGoals().where((g) {
      final inTitle = g.title.toLowerCase().contains(q);
      final inDesc = g.description.toLowerCase().contains(q);
      final inNotes = g.notes.toLowerCase().contains(q);
      final inTasks = g.tasks.any((t) => t.title.toLowerCase().contains(q));
      final inJournal =
          g.journalEntries.any((j) => j.content.toLowerCase().contains(q));
      return inTitle || inDesc || inNotes || inTasks || inJournal;
    }).toList();
  }
}
