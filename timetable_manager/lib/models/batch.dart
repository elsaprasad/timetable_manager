import 'package:hive/hive.dart';

part 'batch.g.dart';

@HiveType(typeId: 3)
class Batch extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  int studentCount;

  @HiveField(3)
  List<String> subjects;

  @HiveField(4)
  String section;

  @HiveField(5)
  int grade;

  Batch({
    required this.id,
    required this.name,
    required this.studentCount,
    required this.subjects,
    required this.section,
    required this.grade,
  });

  Batch copyWith({
    String? name,
    int? studentCount,
    List<String>? subjects,
    String? section,
    int? grade,
  }) {
    return Batch(
      id: id,
      name: name ?? this.name,
      studentCount: studentCount ?? this.studentCount,
      subjects: subjects ?? List.from(this.subjects),
      section: section ?? this.section,
      grade: grade ?? this.grade,
    );
  }
}