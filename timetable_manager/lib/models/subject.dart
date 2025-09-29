import 'package:hive/hive.dart';

part 'subject.g.dart';

@HiveType(typeId: 1)
class Subject extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String code;

  @HiveField(3)
  int periodsPerWeek;

  @HiveField(4)
  String color;

  Subject({
    required this.id,
    required this.name,
    required this.code,
    required this.periodsPerWeek,
    this.color = '#2196F3',
  });

  Subject copyWith({
    String? name,
    String? code,
    int? periodsPerWeek,
    String? color,
  }) {
    return Subject(
      id: id,
      name: name ?? this.name,
      code: code ?? this.code,
      periodsPerWeek: periodsPerWeek ?? this.periodsPerWeek,
      color: color ?? this.color,
    );
  }
}