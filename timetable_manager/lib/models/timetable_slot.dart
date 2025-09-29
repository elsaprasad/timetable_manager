import 'package:hive/hive.dart';

part 'timetable_slot.g.dart';

@HiveType(typeId: 4)
class TimetableSlot extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String batchId;

  @HiveField(2)
  String subjectId;

  @HiveField(3)
  String teacherId;

  @HiveField(4)
  String classroomId;

  @HiveField(5)
  int day;

  @HiveField(6)
  int period;

  @HiveField(7)
  bool isSubstitution;

  @HiveField(8)
  String? originalTeacherId;

  @HiveField(9)
  DateTime? createdAt;

  TimetableSlot({
    required this.id,
    required this.batchId,
    required this.subjectId,
    required this.teacherId,
    required this.classroomId,
    required this.day,
    required this.period,
    this.isSubstitution = false,
    this.originalTeacherId,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  TimetableSlot copyWith({
    String? batchId,
    String? subjectId,
    String? teacherId,
    String? classroomId,
    int? day,
    int? period,
    bool? isSubstitution,
    String? originalTeacherId,
  }) {
    return TimetableSlot(
      id: id,
      batchId: batchId ?? this.batchId,
      subjectId: subjectId ?? this.subjectId,
      teacherId: teacherId ?? this.teacherId,
      classroomId: classroomId ?? this.classroomId,
      day: day ?? this.day,
      period: period ?? this.period,
      isSubstitution: isSubstitution ?? this.isSubstitution,
      originalTeacherId: originalTeacherId ?? this.originalTeacherId,
      createdAt: createdAt,
    );
  }
}