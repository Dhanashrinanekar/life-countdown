import '../models/goal_model.dart';

class InsightSummary {
  final int totalGoals;
  final int activeGoals;
  final int completedGoals;
  final int totalTasks;
  final int completedTasks;
  final int totalJournalEntries;
  final int topStreak;
  final List<JournalEntry> recentReflections;

  const InsightSummary({
    required this.totalGoals,
    required this.activeGoals,
    required this.completedGoals,
    required this.totalTasks,
    required this.completedTasks,
    required this.totalJournalEntries,
    required this.topStreak,
    required this.recentReflections,
  });

  factory InsightSummary.fromGoals(List<GoalModel> goals) {
    final activeGoals = goals.where((goal) => !goal.isCompleted && !goal.isArchived).length;
    final completedGoals = goals.where((goal) => goal.isCompleted).length;
    final totalTasks = goals.fold<int>(0, (sum, goal) => sum + goal.tasks.length);
    final completedTasks = goals.fold<int>(0, (sum, goal) => sum + goal.tasks.where((task) => task.isCompleted).length);
    final totalJournalEntries = goals.fold<int>(0, (sum, goal) => sum + goal.journalEntries.length);
    final topStreak = goals.fold<int>(0, (max, goal) => goal.currentStreak > max ? goal.currentStreak : max);
    final recentReflections = goals
        .expand((goal) => goal.journalEntries)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return InsightSummary(
      totalGoals: goals.length,
      activeGoals: activeGoals,
      completedGoals: completedGoals,
      totalTasks: totalTasks,
      completedTasks: completedTasks,
      totalJournalEntries: totalJournalEntries,
      topStreak: topStreak,
      recentReflections: recentReflections.take(5).toList(),
    );
  }
}
