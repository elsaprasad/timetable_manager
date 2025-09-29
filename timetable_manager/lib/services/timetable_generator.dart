import 'dart:math';
import '../models/teacher.dart';
import '../models/subject.dart';
import '../models/classroom.dart';
import '../models/batch.dart';
import '../models/timetable_slot.dart';
import 'database_service.dart';

class TimetableGenerator {
  final int periodsPerDay;
  final int workingDays;
  final Random _random = Random();

  TimetableGenerator({
    this.periodsPerDay = 8,
    this.workingDays = 5,
  });

  /// Generates a complete timetable for all batches
  Future<bool> generateTimetable() async {
    try {
      // Clear existing timetable
      await DatabaseService.clearTimetable();

      final batches = DatabaseService.getAllBatches();
      final teachers = DatabaseService.getAllTeachers();
      final subjects = DatabaseService.getAllSubjects();
      final classrooms = DatabaseService.getAllClassrooms();

      if (batches.isEmpty || teachers.isEmpty || subjects.isEmpty || classrooms.isEmpty) {
        throw Exception('Missing required data: ensure teachers, subjects, classrooms, and batches are configured');
      }

      // Track usage to avoid conflicts
      final teacherSchedule = <String, List<List<bool>>>{}; // teacherId -> [day][period]
      final classroomSchedule = <String, List<List<bool>>>{}; // classroomId -> [day][period]

      // Initialize schedules
      for (final teacher in teachers) {
        teacherSchedule[teacher.id] = List.generate(workingDays, 
          (day) => List.generate(periodsPerDay, (period) => false));
      }
      for (final classroom in classrooms) {
        classroomSchedule[classroom.id] = List.generate(workingDays, 
          (day) => List.generate(periodsPerDay, (period) => false));
      }

      // Generate timetable for each batch
      for (final batch in batches) {
        final success = await _generateTimetableForBatch(
          batch, teachers, subjects, classrooms,
          teacherSchedule, classroomSchedule
        );
        
        if (!success) {
          throw Exception('Failed to generate timetable for ${batch.name}');
        }
      }

      return true;
    } catch (e) {
      print('Timetable generation error: $e');
      return false;
    }
  }

  /// Generates timetable for a specific batch
  Future<bool> _generateTimetableForBatch(
    Batch batch,
    List<Teacher> teachers,
    List<Subject> subjects,
    List<Classroom> classrooms,
    Map<String, List<List<bool>>> teacherSchedule,
    Map<String, List<List<bool>>> classroomSchedule,
  ) async {
    // Create subject requirements
    final subjectRequirements = <String, int>{};
    for (final subjectId in batch.subjects) {
      final subject = subjects.firstWhere((s) => s.id == subjectId);
      subjectRequirements[subjectId] = subject.periodsPerWeek;
    }

    final List<TimetableSlot> batchSlots = [];
    final batchSchedule = List.generate(workingDays, 
      (day) => List.generate(periodsPerDay, (period) => null as TimetableSlot?));

    // Try to fill all slots using backtracking
    if (!_fillBatchSchedule(
      batch, batchSchedule, subjectRequirements,
      teachers, subjects, classrooms,
      teacherSchedule, classroomSchedule,
      0, 0
    )) {
      return false;
    }

    // Save all slots for this batch
    for (int day = 0; day < workingDays; day++) {
      for (int period = 0; period < periodsPerDay; period++) {
        final slot = batchSchedule[day][period];
        if (slot != null) {
          await DatabaseService.saveTimetableSlot(slot);
          
          // Mark teacher and classroom as busy
          teacherSchedule[slot.teacherId]![day][period] = true;
          classroomSchedule[slot.classroomId]![day][period] = true;
        }
      }
    }

    return true;
  }

  /// Recursive backtracking to fill batch schedule
  bool _fillBatchSchedule(
    Batch batch,
    List<List<TimetableSlot?>> batchSchedule,
    Map<String, int> remainingRequirements,
    List<Teacher> teachers,
    List<Subject> subjects,
    List<Classroom> classrooms,
    Map<String, List<List<bool>>> teacherSchedule,
    Map<String, List<List<bool>>> classroomSchedule,
    int day,
    int period,
  ) {
    // Find next empty slot
    while (day < workingDays) {
      while (period < periodsPerDay && batchSchedule[day][period] != null) {
        period++;
      }
      if (period < periodsPerDay) break;
      day++;
      period = 0;
    }

    // If we've filled all slots, check if requirements are met
    if (day >= workingDays) {
      return remainingRequirements.values.every((count) => count <= 0);
    }

    // Try to assign a subject to this slot
    final availableSubjects = remainingRequirements.entries
        .where((entry) => entry.value > 0)
        .map((entry) => entry.key)
        .toList();

    // Randomize subject order to avoid patterns
    availableSubjects.shuffle(_random);

    for (final subjectId in availableSubjects) {
      final subject = subjects.firstWhere((s) => s.id == subjectId);
      
      // Find available teachers for this subject
      final availableTeachers = teachers
          .where((teacher) => 
              teacher.subjects.contains(subjectId) &&
              teacher.isAvailable(day, period) &&
              !teacherSchedule[teacher.id]![day][period])
          .toList();

      if (availableTeachers.isEmpty) continue;

      // Find available classrooms
      final availableClassrooms = classrooms
          .where((classroom) => 
              (classroom.suitableSubjects.isEmpty || classroom.suitableSubjects.contains(subjectId)) &&
              !classroomSchedule[classroom.id]![day][period])
          .toList();

      if (availableClassrooms.isEmpty) continue;

      // Try each teacher-classroom combination
      for (final teacher in availableTeachers) {
        for (final classroom in availableClassrooms) {
          // Create slot
          final slot = TimetableSlot(
            id: '${batch.id}_${day}_$period',
            batchId: batch.id,
            subjectId: subjectId,
            teacherId: teacher.id,
            classroomId: classroom.id,
            day: day,
            period: period,
          );

          // Place slot temporarily
          batchSchedule[day][period] = slot;
          teacherSchedule[teacher.id]![day][period] = true;
          classroomSchedule[classroom.id]![day][period] = true;
          remainingRequirements[subjectId] = remainingRequirements[subjectId]! - 1;

          // Recursively try to fill remaining slots
          if (_fillBatchSchedule(
            batch, batchSchedule, remainingRequirements,
            teachers, subjects, classrooms,
            teacherSchedule, classroomSchedule,
            day, period + 1
          )) {
            return true;
          }

          // Backtrack
          batchSchedule[day][period] = null;
          teacherSchedule[teacher.id]![day][period] = false;
          classroomSchedule[classroom.id]![day][period] = false;
          remainingRequirements[subjectId] = remainingRequirements[subjectId]! + 1;
        }
      }
    }

    // Try leaving this slot empty and continue
    if (_fillBatchSchedule(
      batch, batchSchedule, remainingRequirements,
      teachers, subjects, classrooms,
      teacherSchedule, classroomSchedule,
      day, period + 1
    )) {
      return true;
    }

    return false;
  }

  /// Validates if a slot assignment is valid
  bool _isValidAssignment(
    TimetableSlot slot,
    List<Teacher> teachers,
    List<Classroom> classrooms,
    Map<String, List<List<bool>>> teacherSchedule,
    Map<String, List<List<bool>>> classroomSchedule,
  ) {
    final teacher = teachers.firstWhere((t) => t.id == slot.teacherId);
    
    // Check teacher availability
    if (!teacher.isAvailable(slot.day, slot.period)) return false;
    
    // Check for conflicts
    if (teacherSchedule[slot.teacherId]![slot.day][slot.period]) return false;
    if (classroomSchedule[slot.classroomId]![slot.day][slot.period]) return false;
    
    // Check classroom suitability
    final classroom = classrooms.firstWhere((c) => c.id == slot.classroomId);
    if (classroom.suitableSubjects.isNotEmpty && 
        !classroom.suitableSubjects.contains(slot.subjectId)) {
      return false;
    }
    
    return true;
  }

  /// Gets optimization statistics
  Map<String, dynamic> getOptimizationStats() {
    final slots = DatabaseService.getAllTimetableSlots();
    final teachers = DatabaseService.getAllTeachers();
    
    if (slots.isEmpty) return {'totalSlots': 0, 'utilization': 0.0};
    
    final totalSlots = slots.length;
    final teacherUtilization = <String, int>{};
    
    for (final slot in slots) {
      teacherUtilization[slot.teacherId] = 
          (teacherUtilization[slot.teacherId] ?? 0) + 1;
    }
    
    final avgUtilization = teacherUtilization.values.isEmpty ? 0.0 :
        teacherUtilization.values.reduce((a, b) => a + b) / teacherUtilization.length;
    
    return {
      'totalSlots': totalSlots,
      'teachersUsed': teacherUtilization.length,
      'averageTeacherLoad': avgUtilization,
      'utilization': totalSlots / (workingDays * periodsPerDay * DatabaseService.getAllBatches().length),
    };
  }
}
