import 'package:flutter_test/flutter_test.dart';
import 'package:rise_up/core/models/goal_model.dart';
import 'package:rise_up/core/utils/insight_utils.dart';

void main() {
  group('GoalInsights', () {
    test('summarizes goals, tasks, streaks, and recent reflections', () {
      final goals = [
        GoalModel(
          id: 'g1',
          title: 'Launch app',
          startDate: DateTime.now().subtract(const Duration(days: 10)),
          endDate: DateTime.now().add(const Duration(days: 20)),
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
          currentStreak: 3,
          longestStreak: 5,
          tasks: [
            TaskModel(id: 't1', title: 'Ship UI', createdAt: DateTime.now()),
            TaskModel(id: 't2', title: 'Write tests', createdAt: DateTime.now(), isCompleted: true),
          ],
          journalEntries: [
            JournalEntry(
              id: 'j1',
              date: DateTime.now(),
              content: 'Great progress',
              createdAt: DateTime.now(),
            ),
          ],
        ),
        GoalModel(
          id: 'g2',
          title: 'Finish docs',
          startDate: DateTime.now().subtract(const Duration(days: 5)),
          endDate: DateTime.now().add(const Duration(days: 5)),
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
          currentStreak: 0,
          longestStreak: 2,
          isCompleted: true,
          tasks: [
            TaskModel(id: 't3', title: 'Write README', createdAt: DateTime.now(), isCompleted: true),
          ],
          journalEntries: [
            JournalEntry(
              id: 'j2',
              date: DateTime.now(),
              content: 'Finished the draft',
              createdAt: DateTime.now(),
            ),
          ],
        ),
      ];

      final insights = InsightSummary.fromGoals(goals);

      expect(insights.totalGoals, 2);
      expect(insights.activeGoals, 1);
      expect(insights.completedGoals, 1);
      expect(insights.totalTasks, 3);
      expect(insights.completedTasks, 2);
      expect(insights.totalJournalEntries, 2);
      expect(insights.topStreak, 3);
    });
  });
}
