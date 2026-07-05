// GENERATED CODE - Hive TypeAdapters for GoalModel and related types.
// These adapters were hand-written to match what `build_runner` would
// generate from the @HiveType/@HiveField annotations in goal_model.dart.
// If you modify goal_model.dart's fields, run:
//   flutter pub run build_runner build --delete-conflicting-outputs
// to regenerate this file, or update it manually to match.

part of 'goal_model.dart';

class GoalModelAdapter extends TypeAdapter<GoalModel> {
  @override
  final int typeId = 0;

  @override
  GoalModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return GoalModel(
      id: fields[0] as String,
      title: fields[1] as String,
      description: fields[2] as String? ?? '',
      startDate: fields[3] as DateTime,
      endDate: fields[4] as DateTime,
      themeColorValue: fields[5] as int? ?? 0xFF6C63FF,
      iconName: fields[6] as String? ?? 'flag',
      coverImagePath: fields[7] as String?,
      category: fields[8] as String? ?? 'General',
      priority: fields[9] as GoalPriority? ?? GoalPriority.medium,
      motivationQuote: fields[10] as String? ?? '',
      notes: fields[11] as String? ?? '',
      tasks: (fields[12] as List?)?.cast<TaskModel>() ?? [],
      journalEntries: (fields[13] as List?)?.cast<JournalEntry>() ?? [],
      createdAt: fields[14] as DateTime,
      isArchived: fields[15] as bool? ?? false,
      isCompleted: fields[16] as bool? ?? false,
      currentStreak: fields[17] as int? ?? 0,
      longestStreak: fields[18] as int? ?? 0,
      lastStreakDate: fields[19] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, GoalModel obj) {
    writer
      ..writeByte(20)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.startDate)
      ..writeByte(4)
      ..write(obj.endDate)
      ..writeByte(5)
      ..write(obj.themeColorValue)
      ..writeByte(6)
      ..write(obj.iconName)
      ..writeByte(7)
      ..write(obj.coverImagePath)
      ..writeByte(8)
      ..write(obj.category)
      ..writeByte(9)
      ..write(obj.priority)
      ..writeByte(10)
      ..write(obj.motivationQuote)
      ..writeByte(11)
      ..write(obj.notes)
      ..writeByte(12)
      ..write(obj.tasks)
      ..writeByte(13)
      ..write(obj.journalEntries)
      ..writeByte(14)
      ..write(obj.createdAt)
      ..writeByte(15)
      ..write(obj.isArchived)
      ..writeByte(16)
      ..write(obj.isCompleted)
      ..writeByte(17)
      ..write(obj.currentStreak)
      ..writeByte(18)
      ..write(obj.longestStreak)
      ..writeByte(19)
      ..write(obj.lastStreakDate);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GoalModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class GoalPriorityAdapter extends TypeAdapter<GoalPriority> {
  @override
  final int typeId = 1;

  @override
  GoalPriority read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return GoalPriority.low;
      case 1:
        return GoalPriority.medium;
      case 2:
        return GoalPriority.high;
      case 3:
        return GoalPriority.critical;
      default:
        return GoalPriority.medium;
    }
  }

  @override
  void write(BinaryWriter writer, GoalPriority obj) {
    switch (obj) {
      case GoalPriority.low:
        writer.writeByte(0);
        break;
      case GoalPriority.medium:
        writer.writeByte(1);
        break;
      case GoalPriority.high:
        writer.writeByte(2);
        break;
      case GoalPriority.critical:
        writer.writeByte(3);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GoalPriorityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class TaskModelAdapter extends TypeAdapter<TaskModel> {
  @override
  final int typeId = 2;

  @override
  TaskModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TaskModel(
      id: fields[0] as String,
      title: fields[1] as String,
      isCompleted: fields[2] as bool? ?? false,
      createdAt: fields[3] as DateTime,
      completedAt: fields[4] as DateTime?,
      isArchived: fields[5] as bool? ?? false,
      sortOrder: fields[6] as int? ?? 0,
    );
  }

  @override
  void write(BinaryWriter writer, TaskModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.isCompleted)
      ..writeByte(3)
      ..write(obj.createdAt)
      ..writeByte(4)
      ..write(obj.completedAt)
      ..writeByte(5)
      ..write(obj.isArchived)
      ..writeByte(6)
      ..write(obj.sortOrder);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class JournalEntryAdapter extends TypeAdapter<JournalEntry> {
  @override
  final int typeId = 3;

  @override
  JournalEntry read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return JournalEntry(
      id: fields[0] as String,
      date: fields[1] as DateTime,
      content: fields[2] as String,
      createdAt: fields[3] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, JournalEntry obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.date)
      ..writeByte(2)
      ..write(obj.content)
      ..writeByte(3)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is JournalEntryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
