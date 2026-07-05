/// A structured breakdown of remaining time between now and a target date.
class CountdownBreakdown {
  final int years;
  final int months;
  final int weeks;
  final int days;
  final int hours;
  final int minutes;
  final int seconds;
  final bool isPast;

  const CountdownBreakdown({
    required this.years,
    required this.months,
    required this.weeks,
    required this.days,
    required this.hours,
    required this.minutes,
    required this.seconds,
    required this.isPast,
  });

  factory CountdownBreakdown.zero() => const CountdownBreakdown(
        years: 0,
        months: 0,
        weeks: 0,
        days: 0,
        hours: 0,
        minutes: 0,
        seconds: 0,
        isPast: true,
      );
}

/// Pure, dependency-free functions for all time/percentage math used across
/// the countdown, progress, and "today" widgets. Kept separate from any
/// Flutter/Riverpod code so it is trivially unit-testable.
class CountdownUtils {
  CountdownUtils._();

  /// Calendar-aware breakdown (years/months are true calendar units, not
  /// fixed-length approximations) of the time between [from] and [target].
  static CountdownBreakdown breakdown(DateTime target, {DateTime? from}) {
    final now = from ?? DateTime.now();

    if (!target.isAfter(now)) {
      return CountdownBreakdown.zero();
    }

    int years = target.year - now.year;
    int months = target.month - now.month;
    int days = target.day - now.day;
    int hours = target.hour - now.hour;
    int minutes = target.minute - now.minute;
    int seconds = target.second - now.second;

    if (seconds < 0) {
      seconds += 60;
      minutes -= 1;
    }
    if (minutes < 0) {
      minutes += 60;
      hours -= 1;
    }
    if (hours < 0) {
      hours += 24;
      days -= 1;
    }
    if (days < 0) {
      // Borrow days from the previous month relative to the target.
      final prevMonth = DateTime(target.year, target.month, 0);
      days += prevMonth.day;
      months -= 1;
    }
    if (months < 0) {
      months += 12;
      years -= 1;
    }

    final weeks = days ~/ 7;
    final remainingDays = days % 7;

    return CountdownBreakdown(
      years: years,
      months: months,
      weeks: weeks,
      days: remainingDays,
      hours: hours,
      minutes: minutes,
      seconds: seconds,
      isPast: false,
    );
  }

  /// Total whole days remaining until [target] (0 if in the past).
  static int totalDaysRemaining(DateTime target, {DateTime? from}) {
    final now = from ?? DateTime.now();
    if (!target.isAfter(now)) return 0;
    final today = DateTime(now.year, now.month, now.day);
    final targetDay = DateTime(target.year, target.month, target.day);
    return targetDay.difference(today).inDays;
  }

  /// Percentage of the overall goal duration elapsed, clamped to [0, 100].
  static double elapsedPercentage({
    required DateTime start,
    required DateTime end,
    DateTime? now,
  }) {
    final current = now ?? DateTime.now();
    final totalMs = end.difference(start).inMilliseconds;
    if (totalMs <= 0) return 100.0;
    final elapsedMs = current.difference(start).inMilliseconds;
    return (elapsedMs / totalMs * 100).clamp(0.0, 100.0);
  }

  static double remainingPercentage({
    required DateTime start,
    required DateTime end,
    DateTime? now,
  }) {
    return 100.0 - elapsedPercentage(start: start, end: end, now: now);
  }

  /// Seconds remaining until local midnight, i.e. the end of "today".
  static Duration timeRemainingToday({DateTime? now}) {
    final current = now ?? DateTime.now();
    final midnight = DateTime(current.year, current.month, current.day + 1);
    return midnight.difference(current);
  }

  /// Percentage of *today* (00:00–24:00) that has already elapsed.
  static double todayElapsedPercentage({DateTime? now}) {
    final current = now ?? DateTime.now();
    final startOfDay = DateTime(current.year, current.month, current.day);
    final elapsed = current.difference(startOfDay).inSeconds;
    return (elapsed / 86400 * 100).clamp(0.0, 100.0);
  }

  /// Percentage of *today* remaining — this is the number that should
  /// continuously count DOWN every second, per the "Today's 24-Hour
  /// Countdown" feature spec.
  static double todayRemainingPercentage({DateTime? now}) {
    return 100.0 - todayElapsedPercentage(now: now);
  }

  /// Formats a number with a leading zero if it's a single digit,
  /// e.g. 8 -> "08".
  static String twoDigits(int n) => n.toString().padLeft(2, '0');
}
