import 'package:hive/hive.dart';

part 'classroom.g.dart';

@HiveType(typeId: 2)
class Classroom extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  int capacity;

  @HiveField(3)
  String type;

  @HiveField(4)
  List<String> suitableSubjects;

  Classroom({
    required this.id,
    required this.name,
    required this.capacity,
    this.type = 'Regular',
    this.suitableSubjects = const [],
  });

  Classroom copyWith({
    String? name,
    int? capacity,
    String? type,
    List<String>? suitableSubjects,
  }) {
    return Classroom(
      id: id,
      name: name ?? this.name,
      capacity: capacity ?? this.capacity,
      type: type ?? this.type,
      suitableSubjects: suitableSubjects ?? List.from(this.suitableSubjects),
    );
  }
}