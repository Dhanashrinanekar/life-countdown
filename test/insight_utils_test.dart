import 'package:flutter_test/flutter_test.dart';
import 'package:rise_up/core/models/goal_model.dart';
import 'package:rise_up/core/utils/insight_utils.dart';

void main() {
  test('builds insight summary from goals', () {
    final goals = [
      GoalModel(
        id: 'goal-1',
        title: 'Write a book',
        startDate: DateTime.now().subtract(const Duration(days: 10)),
        endDate: DateTime.now().add(const Duration(days: 20)),
        createdAt: DateTime.now(),
        currentStreak: 3,
        longestStreak: 5,
        tasks: [
          TaskModel(id: 't1', title: 'Draft chapter', createdAt: DateTime.now()),
          TaskModel(
            id: 't2',
            title: 'Edit summary',
            createdAt: DateTime.now(),
            isCompleted: true,
          ),
        ],
        journalEntries: [
          JournalEntry(
            id: 'j1',
            date: DateTime.now(),
            content: 'Made progress today.',
            createdAt: DateTime.now(),
          ),
        ],
      ),
      GoalModel(
        id: 'goal-2',
        title: 'Run a marathon',
        startDate: DateTime.now().subtract(const Duration(days: 20)),
        endDate: DateTime.now().subtract(const Duration(days: 1)),
        createdAt: DateTime.now(),
        isCompleted: true,
        currentStreak: 0,
        longestStreak: 0,
        tasks: [
          TaskModel(id: 't3', title: 'Finish training', createdAt: DateTime.now()),
        ],
        journalEntries: [
          JournalEntry(
            id: 'j2',
            date: DateTime.now(),
            content: 'Finished the race.',
            createdAt: DateTime.now(),
          ),
        ],
      ),
    ];

    final summary = InsightSummary.fromGoals(goals);

    expect(summary.totalGoals, 2);
    expect(summary.activeGoals, 1);
    expect(summary.completedGoals, 1);
    expect(summary.totalTasks, 3);
    expect(summary.completedTasks, 1);
    expect(summary.totalJournalEntries, 2);
    expect(summary.topStreak, 3);
  });
}
