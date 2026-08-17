import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:collection/collection.dart';
import 'package:intl/intl.dart';
import '../../core/models/goal_model.dart';
import '../../core/providers/goal_providers.dart';
import '../../core/utils/countdown_utils.dart';
import '../../theme/app_theme.dart';
import '../add_goal/add_goal_screen.dart';
import '../widgets/progress_ring.dart';

/// Shows everything about one goal: live countdown breakdown, progress,
/// notes, journal, task tracker, expenses, and timetable.
class GoalDetailScreen extends ConsumerWidget {
  final String goalId;
  const GoalDetailScreen({super.key, required this.goalId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goals = ref.watch(goalListProvider);
    final goal = goals.where((g) => g.id == goalId).firstOrNull;

    if (goal == null) {
      return const Scaffold(body: Center(child: Text('Goal not found')));
    }

    final stats = ref.watch(goalLiveStatsProvider(goalId));
    final color = Color(goal.themeColorValue);
    final cd = stats.countdown;
    final notifier = ref.read(goalListProvider.notifier);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(goal.title),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AddGoalScreen(existingGoal: goal),
                  ),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Delete goal?'),
                    content: const Text('This cannot be undone.'),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text('Cancel')),
                      FilledButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text('Delete')),
                    ],
                  ),
                );
                if (confirmed == true) {
                  await notifier.deleteGoal(goalId);
                  if (context.mounted) Navigator.pop(context);
                }
              },
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Overview'),
              Tab(text: 'Expenses'),
              Tab(text: 'Timetable'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _OverviewTab(
              goal: goal,
              color: color,
              stats: stats,
              cd: cd,
              goalId: goalId,
              notifier: notifier,
            ),
            _ExpensesTab(
              goal: goal,
              color: color,
              onAdd: ({required double amount, required DateTime date, required String category, String note = ''}) {
                return notifier.addExpense(
                  goalId,
                  amount: amount,
                  date: date,
                  category: category,
                  note: note,
                );
              },
              onDelete: (expenseId) => notifier.deleteExpense(goalId, expenseId),
            ),
            _TimetableTab(
              goal: goal,
              color: color,
              onAdd: ({required String day, required String title, required String startTime, required String endTime, String note = ''}) {
                return notifier.addTimetableEntry(
                  goalId,
                  day: day,
                  title: title,
                  startTime: startTime,
                  endTime: endTime,
                  note: note,
                );
              },
              onDelete: (timetableId) => notifier.deleteTimetableEntry(goalId, timetableId),
            ),
          ],
        ),
      ),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  final GoalModel goal;
  final Color color;
  final GoalLiveStats stats;
  final CountdownBreakdown cd;
  final String goalId;
  final GoalListNotifier notifier;

  const _OverviewTab({
    required this.goal,
    required this.color,
    required this.stats,
    required this.cd,
    required this.goalId,
    required this.notifier,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (goal.motivationQuote.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '"${goal.motivationQuote}"',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(fontStyle: FontStyle.italic),
            ),
          ),
          const SizedBox(height: 20),
        ],

        if (goal.notes.trim().isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Notes',
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(goal.notes),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],

        Text('Time Remaining',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        cd.isPast
            ? _ReachedBanner(color: color)
            : Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _CountdownChip(value: cd.years, label: 'Years', color: color),
                  _CountdownChip(value: cd.months, label: 'Months', color: color),
                  _CountdownChip(value: cd.weeks, label: 'Weeks', color: color),
                  _CountdownChip(value: cd.days, label: 'Days', color: color),
                  _CountdownChip(value: cd.hours, label: 'Hours', color: color),
                  _CountdownChip(value: cd.minutes, label: 'Min', color: color),
                  _CountdownChip(value: cd.seconds, label: 'Sec', color: color),
                ],
              ),
        const SizedBox(height: 28),

        Row(
          children: [
            ProgressRing(
              percentage: stats.elapsedPercentage,
              color: AppTheme.smartColorForPercentage(100 - stats.elapsedPercentage),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${stats.elapsedPercentage.toStringAsFixed(1)}% Completed',
                      style: Theme.of(context).textTheme.titleMedium),
                  Text(
                    '${stats.remainingPercentage.toStringAsFixed(1)}% Remaining',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: Theme.of(context).colorScheme.outline),
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: stats.elapsedPercentage / 100,
                    color: color,
                    borderRadius: BorderRadius.circular(8),
                    minHeight: 8,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),

        Text("Today's Time Remaining",
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        Row(
          children: [
            ProgressRing(
              percentage: stats.todayRemainingPercentage,
              color: AppTheme.smartColorForPercentage(stats.todayRemainingPercentage),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Text(
                '${CountdownUtils.twoDigits(stats.todayRemaining.inHours)}h '
                '${CountdownUtils.twoDigits(stats.todayRemaining.inMinutes % 60)}m '
                '${CountdownUtils.twoDigits(stats.todayRemaining.inSeconds % 60)}s '
                'left today',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),

        Text('Reflection Journal',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ReflectionComposer(
                key: const ValueKey('journal_composer'),
                onSubmit: (value) async {
                  await notifier.addJournalEntry(goalId, value);
                },
              ),
              const SizedBox(height: 12),
              ...goal.journalEntries.reversed.map((entry) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.auto_stories_rounded, color: color),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${entry.createdAt.month}/${entry.createdAt.day}',
                                style: Theme.of(context).textTheme.labelMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(entry.content),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 28),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Daily Tasks',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            Text('${stats.completedTasksToday}/${stats.totalTasksToday} Completed'),
          ],
        ),
        const SizedBox(height: 12),
        ...goal.tasks.where((t) => !t.isArchived).map((task) {
          return CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: task.isCompleted,
            onChanged: (_) => notifier.toggleTask(goalId, task.id),
            title: Text(
              task.title,
              style: TextStyle(
                decoration: task.isCompleted ? TextDecoration.lineThrough : null,
              ),
            ),
            secondary: IconButton(
              icon: const Icon(Icons.delete_outline, size: 20),
              onPressed: () => notifier.deleteTask(goalId, task.id),
            ),
            controlAffinity: ListTileControlAffinity.leading,
          );
        }),
        const SizedBox(height: 8),
        _AddTaskField(
          onSubmit: (title) => notifier.addTask(goalId, title),
        ),
      ],
    );
  }
}

class _ExpensesTab extends StatefulWidget {
  final GoalModel goal;
  final Color color;
  final Future<void> Function({
    required double amount,
    required DateTime date,
    required String category,
    String note,
  }) onAdd;
  final Future<void> Function(String expenseId) onDelete;

  const _ExpensesTab({
    required this.goal,
    required this.color,
    required this.onAdd,
    required this.onDelete,
  });

  @override
  State<_ExpensesTab> createState() => _ExpensesTabState();
}

class _ExpensesTabState extends State<_ExpensesTab> {
  final _amountController = TextEditingController();
  final _categoryController = TextEditingController();
  final _noteController = TextEditingController();
  DateTime _selectedDate = DateTime.now();

  @override
  void dispose() {
    _amountController.dispose();
    _categoryController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _saveExpense() async {
    final amountText = _amountController.text.trim();
    if (amountText.isEmpty) return;
    final amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) return;

    await widget.onAdd(
      amount: amount,
      date: _selectedDate,
      category: _categoryController.text.trim().isEmpty
          ? 'General'
          : _categoryController.text.trim(),
      note: _noteController.text.trim(),
    );

    _amountController.clear();
    _categoryController.clear();
    _noteController.clear();
    setState(() => _selectedDate = DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(symbol: '₹');
    final weekStart = DateTime.now().subtract(Duration(days: DateTime.now().weekday - 1));
    final weekStartDate = DateTime(weekStart.year, weekStart.month, weekStart.day);
    final weekEntries = widget.goal.expenses
        .where((e) => !e.date.isBefore(weekStartDate) && !e.date.isAfter(DateTime.now()))
        .toList();
    final totalWeek = weekEntries.fold<double>(0, (sum, e) => sum + e.amount);
    final dailyAverage = weekEntries.isEmpty ? 0.0 : totalWeek / weekEntries.length;
    final byCategory = widget.goal.expenseTotalsByCategory;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          children: [
            Expanded(
              child: _StatCard(
                title: 'This week',
                value: formatter.format(totalWeek),
                color: widget.color,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                title: 'Avg/day',
                value: formatter.format(dailyAverage),
                color: widget.color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (byCategory.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: widget.color.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Category totals',
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                ...byCategory.entries.map((entry) {
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(entry.key),
                      Text(formatter.format(entry.value)),
                    ],
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        Text('Add expense', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        TextField(
          controller: _amountController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Amount'),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _categoryController,
          decoration: const InputDecoration(labelText: 'Category (Food, Rent, Travel...)'),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: _selectedDate,
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
            );
            if (picked != null) {
              setState(() => _selectedDate = picked);
            }
          },
          child: InputDecorator(
            decoration: const InputDecoration(labelText: 'Expense date'),
            child: Text(DateFormat('dd MMM yyyy').format(_selectedDate)),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _noteController,
          maxLines: 2,
          decoration: const InputDecoration(labelText: 'Note (optional)'),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _saveExpense,
          icon: const Icon(Icons.add_circle_outline),
          label: const Text('Save Expense'),
        ),
        const SizedBox(height: 20),
        Text('Expense history', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        if (widget.goal.expenses.isEmpty)
          const Text('No expenses added yet.')
        else
          ...widget.goal.expenses.reversed.map((entry) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${entry.category} • ${formatter.format(entry.amount)}'),
                        if (entry.note.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(entry.note, style: Theme.of(context).textTheme.bodySmall),
                        ],
                        const SizedBox(height: 4),
                        Text(DateFormat('dd MMM yyyy').format(entry.date)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => widget.onDelete(entry.id),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}

class _TimetableTab extends StatefulWidget {
  final GoalModel goal;
  final Color color;
  final Future<void> Function({
    required String day,
    required String title,
    required String startTime,
    required String endTime,
    String note,
  }) onAdd;
  final Future<void> Function(String timetableId) onDelete;

  const _TimetableTab({
    required this.goal,
    required this.color,
    required this.onAdd,
    required this.onDelete,
  });

  @override
  State<_TimetableTab> createState() => _TimetableTabState();
}

class _TimetableTabState extends State<_TimetableTab> {
  final _titleController = TextEditingController();
  final _startController = TextEditingController(text: '09:00');
  final _endController = TextEditingController(text: '10:00');
  final _noteController = TextEditingController();
  String _selectedDay = 'Monday';

  @override
  void dispose() {
    _titleController.dispose();
    _startController.dispose();
    _endController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _saveEntry() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;
    await widget.onAdd(
      day: _selectedDay,
      title: title,
      startTime: _startController.text.trim(),
      endTime: _endController.text.trim(),
      note: _noteController.text.trim(),
    );
    _titleController.clear();
    _noteController.clear();
    _startController.text = '09:00';
    _endController.text = '10:00';
    setState(() => _selectedDay = 'Monday');
  }

  @override
  Widget build(BuildContext context) {
    final days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Add timetable slot', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: days.contains(_selectedDay) ? _selectedDay : 'Monday',
          decoration: const InputDecoration(labelText: 'Day'),
          items: days
              .map((day) => DropdownMenuItem(value: day, child: Text(day)))
              .toList(),
          onChanged: (value) => setState(() => _selectedDay = value ?? 'Monday'),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _titleController,
          decoration: const InputDecoration(labelText: 'Title'),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _startController,
                decoration: const InputDecoration(labelText: 'Start time'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _endController,
                decoration: const InputDecoration(labelText: 'End time'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _noteController,
          maxLines: 2,
          decoration: const InputDecoration(labelText: 'Note (optional)'),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _saveEntry,
          icon: const Icon(Icons.schedule_outlined),
          label: const Text('Save Slot'),
        ),
        const SizedBox(height: 20),
        Text('Schedule', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        if (widget.goal.timetable.isEmpty)
          const Text('No timetable entries added yet.')
        else
          ...days.map((day) {
            final entries = widget.goal.timetable.where((item) => item.day == day).toList();
            if (entries.isEmpty) return const SizedBox();
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(day, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  ...entries.map((entry) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${entry.title} • ${entry.startTime} - ${entry.endTime}'),
                              if (entry.note.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(entry.note, style: Theme.of(context).textTheme.bodySmall),
                              ],
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => widget.onDelete(entry.id),
                        ),
                      ],
                    );
                  }),
                ],
              ),
            );
          }),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;

  const _StatCard({required this.title, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 6),
          Text(value, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _CountdownChip extends StatelessWidget {
  final int value;
  final String label;
  final Color color;
  const _CountdownChip({required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            CountdownUtils.twoDigits(value),
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.w700, color: color),
          ),
          Text(label, style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }
}

class _ReachedBanner extends StatelessWidget {
  final Color color;
  const _ReachedBanner({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(Icons.celebration_rounded, color: color),
          const SizedBox(width: 12),
          const Expanded(child: Text('Target date reached! 🎉')),
        ],
      ),
    );
  }
}

class _ReflectionComposer extends StatefulWidget {
  final Future<void> Function(String value) onSubmit;
  const _ReflectionComposer({super.key, required this.onSubmit});

  @override
  State<_ReflectionComposer> createState() => _ReflectionComposerState();
}

class _ReflectionComposerState extends State<_ReflectionComposer> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    await widget.onSubmit(text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          key: const ValueKey('journal_input'),
          controller: _controller,
          minLines: 2,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'Capture a thought, win, or lesson...',
            border: OutlineInputBorder(),
          ),
          onSubmitted: (_) async => _submit(),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton.tonalIcon(
            onPressed: _submit,
            icon: const Icon(Icons.edit_note_rounded),
            label: const Text('Save Reflection'),
          ),
        ),
      ],
    );
  }
}

class _AddTaskField extends StatefulWidget {
  final ValueChanged<String> onSubmit;
  const _AddTaskField({required this.onSubmit});

  @override
  State<_AddTaskField> createState() => _AddTaskFieldState();
}

class _AddTaskFieldState extends State<_AddTaskField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    widget.onSubmit(text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      decoration: InputDecoration(
        hintText: 'Add a task...',
        suffixIcon: IconButton(
          icon: const Icon(Icons.add_rounded),
          onPressed: _submit,
        ),
      ),
      onSubmitted: (_) => _submit(),
    );
  }
}
