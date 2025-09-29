import 'package:hive/hive.dart';

part 'teacher.g.dart';

@HiveType(typeId: 0)
class Teacher extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  List<String> subjects;

  @HiveField(3)
  List<List<bool>> availability;

  @HiveField(4)
  int maxPeriodsPerDay;

  @HiveField(5)
  int maxPeriodsPerWeek;

  Teacher({
    required this.id,
    required this.name,
    required this.subjects,
    required this.availability,
    this.maxPeriodsPerDay = 8,
    this.maxPeriodsPerWeek = 40,
  });

  bool isAvailable(int day, int period) {
    if (day >= availability.length || period >= availability[day].length) {
      return false;
    }
    return availability[day][period];
  }

  Teacher copyWith({
    String? name,
    List<String>? subjects,
    List<List<bool>>? availability,
    int? maxPeriodsPerDay,
    int? maxPeriodsPerWeek,
  }) {
    return Teacher(
      id: id,
      name: name ?? this.name,
      subjects: subjects ?? List.from(this.subjects),
      availability: availability ?? 
          availability?.map((day) => List<bool>.from(day)).toList() ?? 
          this.availability.map((day) => List<bool>.from(day)).toList(),
      maxPeriodsPerDay: maxPeriodsPerDay ?? this.maxPeriodsPerDay,
      maxPeriodsPerWeek: maxPeriodsPerWeek ?? this.maxPeriodsPerWeek,
    );
  }
}