import '../models/goal_model.dart';

class GoalInsights {
  final int totalGoals;
  final int activeGoals;
  final int completedGoals;
  final int totalTasks;
  final int completedTasks;
  final double completionRate;
  final int longestStreak;
  final int streakGoals;
  final List<JournalEntry> recentReflections;

  const GoalInsights({
    required this.totalGoals,
    required this.activeGoals,
    required this.completedGoals,
    required this.totalTasks,
    required this.completedTasks,
    required this.completionRate,
    required this.longestStreak,
    required this.streakGoals,
    required this.recentReflections,
  });

  factory GoalInsights.fromGoals(List<GoalModel> goals) {
    final activeGoals = goals.where((goal) => !goal.isCompleted && !goal.isArchived).length;
    final completedGoals = goals.where((goal) => goal.isCompleted).length;
    final completedTasks = goals.fold<int>(0, (sum, goal) => sum + goal.tasks.where((task) => task.isCompleted).length);
    final totalTasks = goals.fold<int>(0, (sum, goal) => sum + goal.tasks.length);
    final completionRate = totalTasks == 0 ? 0.0 : (completedTasks / totalTasks) * 100;
    final longestStreak = goals.fold<int>(0, (max, goal) => goal.longestStreak > max ? goal.longestStreak : max);
    final streakGoals = goals.where((goal) => goal.currentStreak > 0).length;
    final recentReflections = goals
        .expand((goal) => goal.journalEntries)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return GoalInsights(
      totalGoals: goals.length,
      activeGoals: activeGoals,
      completedGoals: completedGoals,
      totalTasks: totalTasks,
      completedTasks: completedTasks,
      completionRate: completionRate,
      longestStreak: longestStreak,
      streakGoals: streakGoals,
      recentReflections: recentReflections.take(5).toList(),
    );
  }
}
