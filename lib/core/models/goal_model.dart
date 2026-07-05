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
  final DateTime createdAt;

  @HiveField(15)
  bool isArchived;

  @HiveField(16)
  bool isCompleted;

  @HiveField(17)
  int currentStreak;

  @HiveField(18)
  int longestStreak;

  @HiveField(19)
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
    required this.createdAt,
    this.isArchived = false,
    this.isCompleted = false,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.lastStreakDate,
  })  : tasks = tasks ?? [],
        journalEntries = journalEntries ?? [];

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
