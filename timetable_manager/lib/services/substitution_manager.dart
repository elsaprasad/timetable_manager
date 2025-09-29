import '../models/teacher.dart';
import '../models/timetable_slot.dart';
import 'database_service.dart';

class SubstitutionSuggestion {
  final Teacher teacher;
  final String reason;
  final int priority; // Higher number = better match

  SubstitutionSuggestion({
    required this.teacher,
    required this.reason,
    required this.priority,
  });
}

class SubstitutionManager {
  /// Finds suitable substitute teachers for a given slot
  List<SubstitutionSuggestion> findSubstituteTeachers(TimetableSlot slot) {
    final teachers = DatabaseService.getAllTeachers();
    final subject = DatabaseService.getSubject(slot.subjectId);
    final allSlots = DatabaseService.getAllTimetableSlots();
    
    if (subject == null) return [];
    
    final suggestions = <SubstitutionSuggestion>[];
    
    for (final teacher in teachers) {
      if (teacher.id == slot.teacherId) continue; // Skip original teacher
      
      // Check if teacher is available at this time
      if (!teacher.isAvailable(slot.day, slot.period)) continue;
      
      // Check if teacher is already assigned to another class
      final hasConflict = allSlots.any((s) => 
          s.teacherId == teacher.id && 
          s.day == slot.day && 
          s.period == slot.period &&
          s.id != slot.id);
      
      if (hasConflict) continue;
      
      int priority = 0;
      String reason = '';
      
      // Perfect match - teacher can teach this subject
      if (teacher.subjects.contains(slot.subjectId)) {
        priority = 100;
        reason = 'Can teach ${subject.name}';
      }
      // Good match - teacher has related subjects
      else if (_hasRelatedSubjects(teacher.subjects, slot.subjectId)) {
        priority = 60;
        reason = 'Has related subject expertise';
      }
      // Emergency substitute - any available teacher
      else {
        priority = 20;
        reason = 'Available for emergency substitution';
      }
      
      // Bonus for lower workload
      final teacherLoad = _getTeacherCurrentLoad(teacher.id, slot.day);
      priority += (8 - teacherLoad) * 2; // Less loaded teachers get higher priority
      
      suggestions.add(SubstitutionSuggestion(
        teacher: teacher,
        reason: reason,
        priority: priority,
      ));
    }
    
    // Sort by priority (highest first)
    suggestions.sort((a, b) => b.priority.compareTo(a.priority));
    
    return suggestions;
  }
  
  /// Creates a substitution by updating the timetable slot
  Future<bool> createSubstitution(TimetableSlot originalSlot, Teacher substituteTeacher) async {
    try {
      final substitutionSlot = originalSlot.copyWith(
        teacherId: substituteTeacher.id,
        isSubstitution: true,
        originalTeacherId: originalSlot.teacherId,
      );
      
      await DatabaseService.saveTimetableSlot(substitutionSlot);
      return true;
    } catch (e) {
      print('Error creating substitution: $e');
      return false;
    }
  }
  
  /// Reverts a substitution back to original teacher
  Future<bool> revertSubstitution(TimetableSlot substitutionSlot) async {
    if (!substitutionSlot.isSubstitution || substitutionSlot.originalTeacherId == null) {
      return false;
    }
    
    try {
      final originalSlot = substitutionSlot.copyWith(
        teacherId: substitutionSlot.originalTeacherId!,
        isSubstitution: false,
        originalTeacherId: null,
      );
      
      await DatabaseService.saveTimetableSlot(originalSlot);
      return true;
    } catch (e) {
      print('Error reverting substitution: $e');
      return false;
    }
  }
  
  /// Gets all current substitutions
  List<TimetableSlot> getCurrentSubstitutions() {
    return DatabaseService.getAllTimetableSlots()
        .where((slot) => slot.isSubstitution)
        .toList();
  }
  
  /// Gets substitutions for a specific day
  List<TimetableSlot> getSubstitutionsForDay(int day) {
    return getCurrentSubstitutions()
        .where((slot) => slot.day == day)
        .toList();
  }
  
  /// Checks if subjects are related (for better substitution matching)
  bool _hasRelatedSubjects(List<String> teacherSubjects, String requiredSubject) {
    final relatedSubjects = {
      'math': ['physics'],
      'physics': ['math', 'chemistry'],
      'chemistry': ['physics', 'biology', 'science'],
      'biology': ['chemistry', 'science'],
      'science': ['physics', 'chemistry', 'biology'],
      'english': ['history'],
      'history': ['english', 'geography'],
      'geography': ['history'],
    };
    
    final related = relatedSubjects[requiredSubject] ?? [];
    return teacherSubjects.any((subject) => related.contains(subject));
  }
  
  /// Gets current teaching load for a teacher on a specific day
  int _getTeacherCurrentLoad(String teacherId, int day) {
    return DatabaseService.getAllTimetableSlots()
        .where((slot) => slot.teacherId == teacherId && slot.day == day)
        .length;
  }
  
  /// Gets teacher availability summary
  Map<String, dynamic> getTeacherAvailabilitySummary(String teacherId, int day) {
    final teacher = DatabaseService.getTeacher(teacherId);
    if (teacher == null) return {};
    
    final assignments = DatabaseService.getAllTimetableSlots()
        .where((slot) => slot.teacherId == teacherId && slot.day == day)
        .toList();
    
    final totalPeriods = DatabaseService.getPeriodsPerDay();
    final busyPeriods = assignments.length;
    final availablePeriods = totalPeriods - busyPeriods;
    
    return {
      'totalPeriods': totalPeriods,
      'busyPeriods': busyPeriods,
      'availablePeriods': availablePeriods,
      'utilizationPercent': (busyPeriods / totalPeriods * 100).round(),
      'assignments': assignments,
    };
  }
}
