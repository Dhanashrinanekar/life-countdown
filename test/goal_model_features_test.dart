import 'package:flutter_test/flutter_test.dart';
import 'package:rise_up/core/models/goal_model.dart';

void main() {
  test('goal stores expenses and timetable entries', () {
    final goal = GoalModel(
      id: 'g1',
      title: 'Test goal',
      startDate: DateTime.now(),
      endDate: DateTime.now().add(const Duration(days: 30)),
      createdAt: DateTime.now(),
    );

    goal.expenses.add(
      ExpenseEntry(
        id: 'e1',
        amount: 120,
        category: 'Food',
        date: DateTime.now(),
        note: 'Lunch',
      ),
    );

    goal.timetable.add(
      TimetableEntry(
        id: 't1',
        day: 'Monday',
        title: 'Study',
        startTime: '09:00',
        endTime: '10:30',
        note: 'Deep work',
      ),
    );

    expect(goal.expenses.length, 1);
    expect(goal.timetable.length, 1);
    expect(goal.expenses.first.category, 'Food');
    expect(goal.timetable.first.title, 'Study');
  });
}
