import 'package:flutter/foundation.dart';
import '../models/teacher.dart';
import '../models/subject.dart';
import '../models/classroom.dart';
import '../models/batch.dart';
import '../models/timetable_slot.dart';
import '../services/database_service.dart';
import '../services/timetable_generator.dart';
import '../services/substitution_manager.dart';

class AppStateProvider extends ChangeNotifier {
  List<Teacher> _teachers = [];
  List<Subject> _subjects = [];
  List<Classroom> _classrooms = [];
  List<Batch> _batches = [];
  List<TimetableSlot> _timetableSlots = [];
  
  bool _isLoading = false;
  String? _error;
  
  final TimetableGenerator _timetableGenerator = TimetableGenerator();
  final SubstitutionManager _substitutionManager = SubstitutionManager();

  // Getters
  List<Teacher> get teachers => _teachers;
  List<Subject> get subjects => _subjects;
  List<Classroom> get classrooms => _classrooms;
  List<Batch> get batches => _batches;
  List<TimetableSlot> get timetableSlots => _timetableSlots;
  bool get isLoading => _isLoading;
  String? get error => _error;
  TimetableGenerator get timetableGenerator => _timetableGenerator;
  SubstitutionManager get substitutionManager => _substitutionManager;

  /// Initialize app state
  Future<void> initialize() async {
    _setLoading(true);
    try {
      await loadAllData();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  /// Load all data from database
  Future<void> loadAllData() async {
    _teachers = DatabaseService.getAllTeachers();
    _subjects = DatabaseService.getAllSubjects();
    _classrooms = DatabaseService.getAllClassrooms();
    _batches = DatabaseService.getAllBatches();
    _timetableSlots = DatabaseService.getAllTimetableSlots();
    notifyListeners();
  }

  // Teacher operations
  Future<void> addTeacher(Teacher teacher) async {
    await DatabaseService.saveTeacher(teacher);
    await loadAllData();
  }

  Future<void> updateTeacher(Teacher teacher) async {
    await DatabaseService.saveTeacher(teacher);
    await loadAllData();
  }

  Future<void> deleteTeacher(String id) async {
    await DatabaseService.deleteTeacher(id);
    await loadAllData();
  }

  // Subject operations
  Future<void> addSubject(Subject subject) async {
    await DatabaseService.saveSubject(subject);
    await loadAllData();
  }

  Future<void> updateSubject(Subject subject) async {
    await DatabaseService.saveSubject(subject);
    await loadAllData();
  }

  Future<void> deleteSubject(String id) async {
    await DatabaseService.deleteSubject(id);
    await loadAllData();
  }

  // Classroom operations
  Future<void> addClassroom(Classroom classroom) async {
    await DatabaseService.saveClassroom(classroom);
    await loadAllData();
  }

  Future<void> updateClassroom(Classroom classroom) async {
    await DatabaseService.saveClassroom(classroom);
    await loadAllData();
  }

  Future<void> deleteClassroom(String id) async {
    await DatabaseService.deleteClassroom(id);
    await loadAllData();
  }

  // Batch operations
  Future<void> addBatch(Batch batch) async {
    await DatabaseService.saveBatch(batch);
    await loadAllData();
  }

  Future<void> updateBatch(Batch batch) async {
    await DatabaseService.saveBatch(batch);
    await loadAllData();
  }

  Future<void> deleteBatch(String id) async {
    await DatabaseService.deleteBatch(id);
    await loadAllData();
  }

  // Timetable operations
  Future<bool> generateTimetable() async {
    _setLoading(true);
    try {
      final success = await _timetableGenerator.generateTimetable();
      if (success) {
        await loadAllData();
        _error = null;
      } else {
        _error = 'Failed to generate timetable. Please check your data configuration.';
      }
      return success;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> clearTimetable() async {
    await DatabaseService.clearTimetable();
    await loadAllData();
  }

  // Utility methods
  List<TimetableSlot> getTimetableForBatch(String batchId) {
    return _timetableSlots.where((slot) => slot.batchId == batchId).toList();
  }

  List<TimetableSlot> getTimetableForTeacher(String teacherId) {
    return _timetableSlots.where((slot) => slot.teacherId == teacherId).toList();
  }

  List<TimetableSlot> getTimetableForClassroom(String classroomId) {
    return _timetableSlots.where((slot) => slot.classroomId == classroomId).toList();
  }

  Teacher? getTeacherById(String id) {
    try {
      return _teachers.firstWhere((t) => t.id == id);
    } catch (e) {
      return null;
    }
  }

  Subject? getSubjectById(String id) {
    try {
      return _subjects.firstWhere((s) => s.id == id);
    } catch (e) {
      return null;
    }
  }

  Classroom? getClassroomById(String id) {
    try {
      return _classrooms.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }

  Batch? getBatchById(String id) {
    try {
      return _batches.firstWhere((b) => b.id == id);
    } catch (e) {
      return null;
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
