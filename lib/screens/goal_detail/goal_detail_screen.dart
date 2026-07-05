import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:collection/collection.dart';
import '../../core/providers/goal_providers.dart';
import '../../core/utils/countdown_utils.dart';
import '../../theme/app_theme.dart';
import '../add_goal/add_goal_screen.dart';
import '../widgets/progress_ring.dart';

/// Shows everything about one goal: live countdown breakdown, overall
/// progress, today's 24-hour countdown, and the daily task tracker.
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

    return Scaffold(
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
      ),
      body: ListView(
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

          // Live countdown breakdown (Feature 2)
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

          // Overall progress (Feature 3)
          Row(
            children: [
              ProgressRing(
                percentage: stats.elapsedPercentage,
                color: AppTheme.smartColorForPercentage(
                    100 - stats.elapsedPercentage),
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

          // Today's 24-hour countdown (Feature 4)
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
                color: AppTheme.smartColorForPercentage(
                    stats.todayRemainingPercentage),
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

          // Daily task tracker (Feature 6 & 7)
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
                  decoration:
                      task.isCompleted ? TextDecoration.lineThrough : null,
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
          const Expanded(child: Text("Target date reached! 🎉")),
        ],
      ),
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
