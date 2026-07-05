import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/models/goal_model.dart';
import '../../core/providers/goal_providers.dart';
import '../../core/utils/countdown_utils.dart';
import '../../theme/app_theme.dart';
import 'progress_ring.dart';

/// A rich card for a single goal: live countdown, progress ring, and
/// today's task summary. Tapping opens the goal detail screen.
class GoalCard extends ConsumerWidget {
  final GoalModel goal;
  final VoidCallback onTap;

  const GoalCard({super.key, required this.goal, required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(goalLiveStatsProvider(goal.id));
    final color = Color(goal.themeColorValue);
    final cd = stats.countdown;

    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(28),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color.withValues(alpha: 0.16), Colors.transparent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(Icons.flag_rounded, color: color, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      goal.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  ProgressRing(
                    percentage: stats.elapsedPercentage,
                    size: 48,
                    strokeWidth: 5,
                    color: AppTheme.smartColorForPercentage(
                        100 - stats.elapsedPercentage),
                    centerChild: Text(
                      '${stats.elapsedPercentage.round()}%',
                      style: const TextStyle(
                          fontSize: 11, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              cd.isPast
                  ? Text(
                      'Goal date reached',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _TimeUnit(value: cd.days, label: 'Days'),
                        _TimeUnit(value: cd.hours, label: 'Hrs'),
                        _TimeUnit(value: cd.minutes, label: 'Min'),
                        _TimeUnit(value: cd.seconds, label: 'Sec'),
                      ],
                    ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Today: ${stats.completedTasksToday}/${stats.totalTasksToday} tasks',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Text(
                    '${CountdownUtils.twoDigits(stats.todayRemainingPercentage.round())}% left today',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: color,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimeUnit extends StatelessWidget {
  final int value;
  final String label;
  const _TimeUnit({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          CountdownUtils.twoDigits(value),
          style: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          label,
          style: Theme.of(context)
              .textTheme
              .labelSmall
              ?.copyWith(color: Theme.of(context).colorScheme.outline),
        ),
      ],
    );
  }
}
