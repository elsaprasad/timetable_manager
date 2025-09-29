import 'package:hive_flutter/hive_flutter.dart';
import '../models/teacher.dart';
import '../models/subject.dart';
import '../models/classroom.dart';
import '../models/batch.dart';
import '../models/timetable_slot.dart';

class DatabaseService {
  static const String teachersBox = 'teachers';
  static const String subjectsBox = 'subjects';
  static const String classroomsBox = 'classrooms';
  static const String batchesBox = 'batches';
  static const String timetableBox = 'timetable';
  static const String settingsBox = 'settings';

  static Future<void> initialize() async {
    await Hive.initFlutter();
    
    // Register adapters
    Hive.registerAdapter(TeacherAdapter());
    Hive.registerAdapter(SubjectAdapter());
    Hive.registerAdapter(ClassroomAdapter());
    Hive.registerAdapter(BatchAdapter());
    Hive.registerAdapter(TimetableSlotAdapter());

    // Open boxes
    await Hive.openBox<Teacher>(teachersBox);
    await Hive.openBox<Subject>(subjectsBox);
    await Hive.openBox<Classroom>(classroomsBox);
    await Hive.openBox<Batch>(batchesBox);
    await Hive.openBox<TimetableSlot>(timetableBox);
    await Hive.openBox(settingsBox);

    // Initialize with dummy data if empty
    await _initializeDummyData();
  }

  // Teachers CRUD
  static Future<void> saveTeacher(Teacher teacher) async {
    final box = Hive.box<Teacher>(teachersBox);
    await box.put(teacher.id, teacher);
  }

  static List<Teacher> getAllTeachers() {
    final box = Hive.box<Teacher>(teachersBox);
    return box.values.toList();
  }

  static Teacher? getTeacher(String id) {
    final box = Hive.box<Teacher>(teachersBox);
    return box.get(id);
  }

  static Future<void> deleteTeacher(String id) async {
    final box = Hive.box<Teacher>(teachersBox);
    await box.delete(id);
  }

  // Subjects CRUD
  static Future<void> saveSubject(Subject subject) async {
    final box = Hive.box<Subject>(subjectsBox);
    await box.put(subject.id, subject);
  }

  static List<Subject> getAllSubjects() {
    final box = Hive.box<Subject>(subjectsBox);
    return box.values.toList();
  }

  static Subject? getSubject(String id) {
    final box = Hive.box<Subject>(subjectsBox);
    return box.get(id);
  }

  static Future<void> deleteSubject(String id) async {
    final box = Hive.box<Subject>(subjectsBox);
    await box.delete(id);
  }

  // Classrooms CRUD
  static Future<void> saveClassroom(Classroom classroom) async {
    final box = Hive.box<Classroom>(classroomsBox);
    await box.put(classroom.id, classroom);
  }

  static List<Classroom> getAllClassrooms() {
    final box = Hive.box<Classroom>(classroomsBox);
    return box.values.toList();
  }

  static Classroom? getClassroom(String id) {
    final box = Hive.box<Classroom>(classroomsBox);
    return box.get(id);
  }

  static Future<void> deleteClassroom(String id) async {
    final box = Hive.box<Classroom>(classroomsBox);
    await box.delete(id);
  }

  // Batches CRUD
  static Future<void> saveBatch(Batch batch) async {
    final box = Hive.box<Batch>(batchesBox);
    await box.put(batch.id, batch);
  }

  static List<Batch> getAllBatches() {
    final box = Hive.box<Batch>(batchesBox);
    return box.values.toList();
  }

  static Batch? getBatch(String id) {
    final box = Hive.box<Batch>(batchesBox);
    return box.get(id);
  }

  static Future<void> deleteBatch(String id) async {
    final box = Hive.box<Batch>(batchesBox);
    await box.delete(id);
  }

  // Timetable CRUD
  static Future<void> saveTimetableSlot(TimetableSlot slot) async {
    final box = Hive.box<TimetableSlot>(timetableBox);
    await box.put(slot.id, slot);
  }

  static List<TimetableSlot> getAllTimetableSlots() {
    final box = Hive.box<TimetableSlot>(timetableBox);
    return box.values.toList();
  }

  static Future<void> clearTimetable() async {
    final box = Hive.box<TimetableSlot>(timetableBox);
    await box.clear();
  }

  static List<TimetableSlot> getTimetableForBatch(String batchId) {
    final box = Hive.box<TimetableSlot>(timetableBox);
    return box.values.where((slot) => slot.batchId == batchId).toList();
  }

  static List<TimetableSlot> getTimetableForTeacher(String teacherId) {
    final box = Hive.box<TimetableSlot>(timetableBox);
    return box.values.where((slot) => slot.teacherId == teacherId).toList();
  }

  static List<TimetableSlot> getTimetableForClassroom(String classroomId) {
    final box = Hive.box<TimetableSlot>(timetableBox);
    return box.values.where((slot) => slot.classroomId == classroomId).toList();
  }

  // Settings
  static Future<void> saveSetting(String key, dynamic value) async {
    final box = Hive.box(settingsBox);
    await box.put(key, value);
  }

  static T? getSetting<T>(String key) {
    final box = Hive.box(settingsBox);
    return box.get(key);
  }

  static int getPeriodsPerDay() => getSetting<int>('periodsPerDay') ?? 8;
  static int getWorkingDays() => getSetting<int>('workingDays') ?? 5;

  // Initialize with dummy data
  static Future<void> _initializeDummyData() async {
    if (getAllTeachers().isEmpty) {
      await _createDummyData();
    }
  }

  static Future<void> _createDummyData() async {
    // Create subjects
    final subjects = [
      Subject(id: 'math', name: 'Mathematics', code: 'MATH', periodsPerWeek: 6, color: '#FF5722'),
      Subject(id: 'english', name: 'English', code: 'ENG', periodsPerWeek: 5, color: '#2196F3'),
      Subject(id: 'science', name: 'Science', code: 'SCI', periodsPerWeek: 6, color: '#4CAF50'),
      Subject(id: 'history', name: 'History', code: 'HIST', periodsPerWeek: 4, color: '#9C27B0'),
      Subject(id: 'geography', name: 'Geography', code: 'GEO', periodsPerWeek: 3, color: '#FF9800'),
      Subject(id: 'physics', name: 'Physics', code: 'PHY', periodsPerWeek: 5, color: '#607D8B'),
      Subject(id: 'chemistry', name: 'Chemistry', code: 'CHEM', periodsPerWeek: 5, color: '#795548'),
      Subject(id: 'biology', name: 'Biology', code: 'BIO', periodsPerWeek: 4, color: '#8BC34A'),
    ];

    for (final subject in subjects) {
      await saveSubject(subject);
    }

    // Create classrooms
    final classrooms = [
      Classroom(id: 'room1', name: 'Room 101', capacity: 40, type: 'Regular'),
      Classroom(id: 'room2', name: 'Room 102', capacity: 40, type: 'Regular'),
      Classroom(id: 'room3', name: 'Room 103', capacity: 40, type: 'Regular'),
      Classroom(id: 'room4', name: 'Science Lab', capacity: 30, type: 'Lab', suitableSubjects: ['science', 'physics', 'chemistry', 'biology']),
      Classroom(id: 'room5', name: 'Room 105', capacity: 45, type: 'Regular'),
      Classroom(id: 'room6', name: 'Room 106', capacity: 35, type: 'Regular'),
    ];

    for (final classroom in classrooms) {
      await saveClassroom(classroom);
    }

    // Create teachers with full availability (5 days, 8 periods each)
    final defaultAvailability = List.generate(5, (day) => List.generate(8, (period) => true));
    
    final teachers = [
      Teacher(id: 'teacher1', name: 'Mr. John Smith', subjects: ['math', 'physics'], availability: defaultAvailability),
      Teacher(id: 'teacher2', name: 'Ms. Sarah Johnson', subjects: ['english'], availability: defaultAvailability),
      Teacher(id: 'teacher3', name: 'Dr. Michael Brown', subjects: ['science', 'chemistry'], availability: defaultAvailability),
      Teacher(id: 'teacher4', name: 'Ms. Emily Davis', subjects: ['history', 'geography'], availability: defaultAvailability),
      Teacher(id: 'teacher5', name: 'Mr. David Wilson', subjects: ['math'], availability: defaultAvailability),
      Teacher(id: 'teacher6', name: 'Ms. Lisa Anderson', subjects: ['biology', 'science'], availability: defaultAvailability),
      Teacher(id: 'teacher7', name: 'Mr. Robert Taylor', subjects: ['physics', 'chemistry'], availability: defaultAvailability),
      Teacher(id: 'teacher8', name: 'Ms. Jennifer Lee', subjects: ['english', 'history'], availability: defaultAvailability),
    ];

    for (final teacher in teachers) {
      await saveTeacher(teacher);
    }

    // Create batches
    final batches = [
      Batch(id: 'class10a', name: 'Class 10A', studentCount: 35, subjects: ['math', 'english', 'science', 'history', 'geography'], section: 'A', grade: 10),
      Batch(id: 'class10b', name: 'Class 10B', studentCount: 32, subjects: ['math', 'english', 'science', 'history', 'geography'], section: 'B', grade: 10),
      Batch(id: 'class11sci', name: 'Class 11 Science', studentCount: 28, subjects: ['math', 'physics', 'chemistry', 'biology', 'english'], section: 'Science', grade: 11),
      Batch(id: 'class12sci', name: 'Class 12 Science', studentCount: 30, subjects: ['math', 'physics', 'chemistry', 'biology', 'english'], section: 'Science', grade: 12),
    ];

    for (final batch in batches) {
      await saveBatch(batch);
    }

    // Save default settings
    await saveSetting('periodsPerDay', 8);
    await saveSetting('workingDays', 5);
    await saveSetting('schoolName', 'Demo High School');
  }
}
