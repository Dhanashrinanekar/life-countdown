import 'package:hive/hive.dart';

part 'goal_model.g.dart';

/// Priority levels a user can assign to a goal.
@HiveType(typeId: 1)
enum GoalPriority {
  @HiveField(0)
  low,
  @HiveField(1)
  medium,
  @HiveField(2)
  high,
  @HiveField(3)
  critical,
}

/// A single daily task attached to a goal.
@HiveType(typeId: 2)
class TaskModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  bool isCompleted;

  @HiveField(3)
  final DateTime createdAt;

  @HiveField(4)
  DateTime? completedAt;

  @HiveField(5)
  bool isArchived;

  @HiveField(6)
  int sortOrder;

  TaskModel({
    required this.id,
    required this.title,
    this.isCompleted = false,
    required this.createdAt,
    this.completedAt,
    this.isArchived = false,
    this.sortOrder = 0,
  });

  TaskModel copyWith({
    String? title,
    bool? isCompleted,
    DateTime? completedAt,
    bool? isArchived,
    int? sortOrder,
  }) {
    return TaskModel(
      id: id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt,
      completedAt: completedAt ?? this.completedAt,
      isArchived: isArchived ?? this.isArchived,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'isCompleted': isCompleted,
        'createdAt': createdAt.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
        'isArchived': isArchived,
        'sortOrder': sortOrder,
      };

  factory TaskModel.fromJson(Map<String, dynamic> json) => TaskModel(
        id: json['id'] as String,
        title: json['title'] as String,
        isCompleted: json['isCompleted'] as bool? ?? false,
        createdAt: DateTime.parse(json['createdAt'] as String),
        completedAt: json['completedAt'] != null
            ? DateTime.parse(json['completedAt'] as String)
            : null,
        isArchived: json['isArchived'] as bool? ?? false,
        sortOrder: json['sortOrder'] as int? ?? 0,
      );
}

/// A single day's journal entry for a goal.
@HiveType(typeId: 3)
class JournalEntry {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime date;

  @HiveField(2)
  String content;

  @HiveField(3)
  final DateTime createdAt;

  JournalEntry({
    required this.id,
    required this.date,
    required this.content,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'content': content,
        'createdAt': createdAt.toIso8601String(),
      };

  factory JournalEntry.fromJson(Map<String, dynamic> json) => JournalEntry(
        id: json['id'] as String,
        date: DateTime.parse(json['date'] as String),
        content: json['content'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

/// A daily expense entry related to a goal.
@HiveType(typeId: 4)
class ExpenseEntry {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime date;

  @HiveField(2)
  double amount;

  @HiveField(3)
  String category;

  @HiveField(4)
  String note;

  ExpenseEntry({
    required this.id,
    required this.date,
    required this.amount,
    required this.category,
    this.note = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'amount': amount,
        'category': category,
        'note': note,
      };

  factory ExpenseEntry.fromJson(Map<String, dynamic> json) => ExpenseEntry(
        id: json['id'] as String,
        date: DateTime.parse(json['date'] as String),
        amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
        category: json['category'] as String? ?? 'General',
        note: json['note'] as String? ?? '',
      );
}

/// A time block entry for a schedule/timetable.
@HiveType(typeId: 5)
class TimetableEntry {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String day;

  @HiveField(2)
  String title;

  @HiveField(3)
  String startTime;

  @HiveField(4)
  String endTime;

  @HiveField(5)
  String note;

  TimetableEntry({
    required this.id,
    required this.day,
    required this.title,
    required this.startTime,
    required this.endTime,
    this.note = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'day': day,
        'title': title,
        'startTime': startTime,
        'endTime': endTime,
        'note': note,
      };

  factory TimetableEntry.fromJson(Map<String, dynamic> json) => TimetableEntry(
        id: json['id'] as String,
        day: json['day'] as String? ?? 'Monday',
        title: json['title'] as String? ?? '',
        startTime: json['startTime'] as String? ?? '09:00',
        endTime: json['endTime'] as String? ?? '10:00',
        note: json['note'] as String? ?? '',
      );
}

/// The core Goal entity stored in Hive.
@HiveType(typeId: 0)
class GoalModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String description;

  @HiveField(3)
  DateTime startDate;

  @HiveField(4)
  DateTime endDate;

  @HiveField(5)
  int themeColorValue;

  @HiveField(6)
  String iconName;

  @HiveField(7)
  String? coverImagePath;

  @HiveField(8)
  String category;

  @HiveField(9)
  GoalPriority priority;

  @HiveField(10)
  String motivationQuote;

  @HiveField(11)
  String notes;

  @HiveField(12)
  List<TaskModel> tasks;

  @HiveField(13)
  List<JournalEntry> journalEntries;

  @HiveField(14)
  List<ExpenseEntry> expenses;

  @HiveField(15)
  List<TimetableEntry> timetable;

  @HiveField(16)
  final DateTime createdAt;

  @HiveField(17)
  bool isArchived;

  @HiveField(18)
  bool isCompleted;

  @HiveField(19)
  int currentStreak;

  @HiveField(20)
  int longestStreak;

  @HiveField(21)
  DateTime? lastStreakDate;

  GoalModel({
    required this.id,
    required this.title,
    this.description = '',
    required this.startDate,
    required this.endDate,
    this.themeColorValue = 0xFF6C63FF,
    this.iconName = 'flag',
    this.coverImagePath,
    this.category = 'General',
    this.priority = GoalPriority.medium,
    this.motivationQuote = '',
    this.notes = '',
    List<TaskModel>? tasks,
    List<JournalEntry>? journalEntries,
    List<ExpenseEntry>? expenses,
    List<TimetableEntry>? timetable,
    required this.createdAt,
    this.isArchived = false,
    this.isCompleted = false,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.lastStreakDate,
  })  : tasks = tasks ?? [],
        journalEntries = journalEntries ?? [],
        expenses = expenses ?? [],
        timetable = timetable ?? [];

  /// Total duration of the goal, in days (minimum 1 to avoid div-by-zero).
  int get totalDurationDays {
    final diff = endDate.difference(startDate).inDays;
    return diff <= 0 ? 1 : diff;
  }

  /// Days elapsed since start (clamped between 0 and total duration).
  int get elapsedDays {
    final now = DateTime.now();
    if (now.isBefore(startDate)) return 0;
    final elapsed = now.difference(startDate).inDays;
    return elapsed.clamp(0, totalDurationDays);
  }

  /// Overall elapsed percentage of the goal (0.0 - 100.0).
  double get elapsedPercentage {
    return (elapsedDays / totalDurationDays * 100).clamp(0.0, 100.0);
  }

  /// Overall remaining percentage of the goal (0.0 - 100.0).
  double get remainingPercentage => 100.0 - elapsedPercentage;

  /// Whether the goal's end date has already passed.
  bool get isExpired => DateTime.now().isAfter(endDate);

  double get weeklyExpenseTotal {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final weekStart = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
    return expenses
        .where((entry) => !entry.date.isBefore(weekStart) && !entry.date.isAfter(now))
        .fold(0.0, (sum, entry) => sum + entry.amount);
  }

  Map<String, double> get expenseTotalsByCategory {
    final totals = <String, double>{};
    for (final entry in expenses) {
      totals[entry.category] = (totals[entry.category] ?? 0.0) + entry.amount;
    }
    return totals;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'themeColorValue': themeColorValue,
        'iconName': iconName,
        'coverImagePath': coverImagePath,
        'category': category,
        'priority': priority.index,
        'motivationQuote': motivationQuote,
        'notes': notes,
        'tasks': tasks.map((t) => t.toJson()).toList(),
        'journalEntries': journalEntries.map((j) => j.toJson()).toList(),
        'expenses': expenses.map((e) => e.toJson()).toList(),
        'timetable': timetable.map((t) => t.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
        'isArchived': isArchived,
        'isCompleted': isCompleted,
        'currentStreak': currentStreak,
        'longestStreak': longestStreak,
        'lastStreakDate': lastStreakDate?.toIso8601String(),
      };

  factory GoalModel.fromJson(Map<String, dynamic> json) => GoalModel(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String? ?? '',
        startDate: DateTime.parse(json['startDate'] as String),
        endDate: DateTime.parse(json['endDate'] as String),
        themeColorValue: json['themeColorValue'] as int? ?? 0xFF6C63FF,
        iconName: json['iconName'] as String? ?? 'flag',
        coverImagePath: json['coverImagePath'] as String?,
        category: json['category'] as String? ?? 'General',
        priority: GoalPriority.values[json['priority'] as int? ?? 1],
        motivationQuote: json['motivationQuote'] as String? ?? '',
        notes: json['notes'] as String? ?? '',
        tasks: (json['tasks'] as List<dynamic>? ?? [])
            .map((t) => TaskModel.fromJson(t as Map<String, dynamic>))
            .toList(),
        journalEntries: (json['journalEntries'] as List<dynamic>? ?? [])
            .map((j) => JournalEntry.fromJson(j as Map<String, dynamic>))
            .toList(),
        expenses: (json['expenses'] as List<dynamic>? ?? [])
            .map((e) => ExpenseEntry.fromJson(e as Map<String, dynamic>))
            .toList(),
        timetable: (json['timetable'] as List<dynamic>? ?? [])
            .map((t) => TimetableEntry.fromJson(t as Map<String, dynamic>))
            .toList(),
        createdAt: DateTime.parse(json['createdAt'] as String),
        isArchived: json['isArchived'] as bool? ?? false,
        isCompleted: json['isCompleted'] as bool? ?? false,
        currentStreak: json['currentStreak'] as int? ?? 0,
        longestStreak: json['longestStreak'] as int? ?? 0,
        lastStreakDate: json['lastStreakDate'] != null
            ? DateTime.parse(json['lastStreakDate'] as String)
            : null,
      );
}
