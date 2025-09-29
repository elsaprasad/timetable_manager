import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state_provider.dart';
import '../models/teacher.dart';
import '../models/subject.dart';
import '../models/classroom.dart';
import '../models/batch.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({Key? key}) : super(key: key);

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Teachers', icon: Icon(Icons.person)),
            Tab(text: 'Subjects', icon: Icon(Icons.book)),
            Tab(text: 'Classrooms', icon: Icon(Icons.room)),
            Tab(text: 'Batches', icon: Icon(Icons.group)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.auto_fix_high),
            onPressed: () => _showGenerateTimetableDialog(context),
            tooltip: 'Generate Timetable',
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _TeachersTab(),
          _SubjectsTab(),
          _ClassroomsTab(),
          _BatchesTab(),
        ],
      ),
    );
  }

  void _showGenerateTimetableDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Generate Timetable'),
        content: const Text('This will replace the current timetable. Continue?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final provider = context.read<AppStateProvider>();
              final success = await provider.generateTimetable();
              
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(success 
                      ? 'Timetable generated successfully!' 
                      : 'Failed to generate timetable'),
                    backgroundColor: success ? Colors.green : Colors.red,
                  ),
                );
              }
            },
            child: const Text('Generate'),
          ),
        ],
      ),
    );
  }
}

class _TeachersTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<AppStateProvider>(
      builder: (context, provider, child) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Teachers (${provider.teachers.length})', 
                       style: Theme.of(context).textTheme.headlineSmall),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text('Add Teacher'),
                    onPressed: () => _showTeacherDialog(context),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: provider.teachers.length,
                itemBuilder: (context, index) {
                  final teacher = provider.teachers[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Text(teacher.name[0]),
                      ),
                      title: Text(teacher.name),
                      subtitle: Text('Subjects: ${teacher.subjects.join(", ")}'),
                      trailing: PopupMenuButton(
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [Icon(Icons.edit), SizedBox(width: 8), Text('Edit')],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [Icon(Icons.delete, color: Colors.red), SizedBox(width: 8), Text('Delete')],
                            ),
                          ),
                        ],
                        onSelected: (value) {
                          if (value == 'edit') {
                            _showTeacherDialog(context, teacher);
                          } else if (value == 'delete') {
                            _confirmDelete(context, 'teacher', teacher.name, () {
                              provider.deleteTeacher(teacher.id);
                            });
                          }
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  void _showTeacherDialog(BuildContext context, [Teacher? teacher]) {
    final nameController = TextEditingController(text: teacher?.name ?? '');
    final provider = context.read<AppStateProvider>();
    List<String> selectedSubjects = List.from(teacher?.subjects ?? []);

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(teacher == null ? 'Add Teacher' : 'Edit Teacher'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              const SizedBox(height: 16),
              const Text('Subjects:'),
              ...provider.subjects.map((subject) => CheckboxListTile(
                title: Text(subject.name),
                value: selectedSubjects.contains(subject.id),
                onChanged: (value) {
                  setState(() {
                    if (value == true) {
                      selectedSubjects.add(subject.id);
                    } else {
                      selectedSubjects.remove(subject.id);
                    }
                  });
                },
              )),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isNotEmpty && selectedSubjects.isNotEmpty) {
                  final defaultAvailability = List.generate(5, 
                    (day) => List.generate(8, (period) => true));
                  
                  final newTeacher = Teacher(
                    id: teacher?.id ?? 'teacher_${DateTime.now().millisecondsSinceEpoch}',
                    name: nameController.text,
                    subjects: selectedSubjects,
                    availability: teacher?.availability ?? defaultAvailability,
                  );
                  
                  if (teacher == null) {
                    provider.addTeacher(newTeacher);
                  } else {
                    provider.updateTeacher(newTeacher);
                  }
                  Navigator.pop(context);
                }
              },
              child: Text(teacher == null ? 'Add' : 'Update'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubjectsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<AppStateProvider>(
      builder: (context, provider, child) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Subjects (${provider.subjects.length})', 
                       style: Theme.of(context).textTheme.headlineSmall),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text('Add Subject'),
                    onPressed: () => _showSubjectDialog(context),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: provider.subjects.length,
                itemBuilder: (context, index) {
                  final subject = provider.subjects[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: ListTile(
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Color(int.parse(subject.color.replaceAll('#', '0xFF'))),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            subject.code,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      title: Text(subject.name),
                      subtitle: Text('${subject.periodsPerWeek} periods/week'),
                      trailing: PopupMenuButton(
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [Icon(Icons.edit), SizedBox(width: 8), Text('Edit')],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [Icon(Icons.delete, color: Colors.red), SizedBox(width: 8), Text('Delete')],
                            ),
                          ),
                        ],
                        onSelected: (value) {
                          if (value == 'edit') {
                            _showSubjectDialog(context, subject);
                          } else if (value == 'delete') {
                            _confirmDelete(context, 'subject', subject.name, () {
                              provider.deleteSubject(subject.id);
                            });
                          }
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  void _showSubjectDialog(BuildContext context, [Subject? subject]) {
    final nameController = TextEditingController(text: subject?.name ?? '');
    final codeController = TextEditingController(text: subject?.code ?? '');
    final periodsController = TextEditingController(
      text: subject?.periodsPerWeek.toString() ?? '4');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(subject == null ? 'Add Subject' : 'Edit Subject'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Subject Name'),
            ),
            TextField(
              controller: codeController,
              decoration: const InputDecoration(labelText: 'Subject Code'),
            ),
            TextField(
              controller: periodsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Periods per Week'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty && 
                  codeController.text.isNotEmpty &&
                  int.tryParse(periodsController.text) != null) {
                
                final newSubject = Subject(
                  id: subject?.id ?? 'subject_${DateTime.now().millisecondsSinceEpoch}',
                  name: nameController.text,
                  code: codeController.text,
                  periodsPerWeek: int.parse(periodsController.text),
                  color: subject?.color ?? '#2196F3',
                );
                
                final provider = context.read<AppStateProvider>();
                if (subject == null) {
                  provider.addSubject(newSubject);
                } else {
                  provider.updateSubject(newSubject);
                }
                Navigator.pop(context);
              }
            },
            child: Text(subject == null ? 'Add' : 'Update'),
          ),
        ],
      ),
    );
  }
}

class _ClassroomsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<AppStateProvider>(
      builder: (context, provider, child) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Classrooms (${provider.classrooms.length})', 
                       style: Theme.of(context).textTheme.headlineSmall),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text('Add Classroom'),
                    onPressed: () => _showClassroomDialog(context),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: provider.classrooms.length,
                itemBuilder: (context, index) {
                  final classroom = provider.classrooms[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: ListTile(
                      leading: const Icon(Icons.room, color: Colors.indigo),
                      title: Text(classroom.name),
                      subtitle: Text('${classroom.type} • Capacity: ${classroom.capacity}'),
                      trailing: PopupMenuButton(
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [Icon(Icons.edit), SizedBox(width: 8), Text('Edit')],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [Icon(Icons.delete, color: Colors.red), SizedBox(width: 8), Text('Delete')],
                            ),
                          ),
                        ],
                        onSelected: (value) {
                          if (value == 'edit') {
                            _showClassroomDialog(context, classroom);
                          } else if (value == 'delete') {
                            _confirmDelete(context, 'classroom', classroom.name, () {
                              provider.deleteClassroom(classroom.id);
                            });
                          }
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  void _showClassroomDialog(BuildContext context, [Classroom? classroom]) {
    final nameController = TextEditingController(text: classroom?.name ?? '');
    final capacityController = TextEditingController(
      text: classroom?.capacity.toString() ?? '40');
    final typeController = TextEditingController(text: classroom?.type ?? 'Regular');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(classroom == null ? 'Add Classroom' : 'Edit Classroom'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Classroom Name'),
            ),
            TextField(
              controller: capacityController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Capacity'),
            ),
            TextField(
              controller: typeController,
              decoration: const InputDecoration(labelText: 'Type'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty && 
                  int.tryParse(capacityController.text) != null) {
                
                final newClassroom = Classroom(
                  id: classroom?.id ?? 'classroom_${DateTime.now().millisecondsSinceEpoch}',
                  name: nameController.text,
                  capacity: int.parse(capacityController.text),
                  type: typeController.text,
                  suitableSubjects: classroom?.suitableSubjects ?? [],
                );
                
                final provider = context.read<AppStateProvider>();
                if (classroom == null) {
                  provider.addClassroom(newClassroom);
                } else {
                  provider.updateClassroom(newClassroom);
                }
                Navigator.pop(context);
              }
            },
            child: Text(classroom == null ? 'Add' : 'Update'),
          ),
        ],
      ),
    );
  }
}

class _BatchesTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<AppStateProvider>(
      builder: (context, provider, child) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Batches (${provider.batches.length})', 
                       style: Theme.of(context).textTheme.headlineSmall),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text('Add Batch'),
                    onPressed: () => _showBatchDialog(context),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: provider.batches.length,
                itemBuilder: (context, index) {
                  final batch = provider.batches[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.indigo,
                        child: Text(
                          batch.grade.toString(),
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      title: Text(batch.name),
                      subtitle: Text('${batch.studentCount} students • ${batch.subjects.length} subjects'),
                      trailing: PopupMenuButton(
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [Icon(Icons.edit), SizedBox(width: 8), Text('Edit')],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [Icon(Icons.delete, color: Colors.red), SizedBox(width: 8), Text('Delete')],
                            ),
                          ),
                        ],
                        onSelected: (value) {
                          if (value == 'edit') {
                            _showBatchDialog(context, batch);
                          } else if (value == 'delete') {
                            _confirmDelete(context, 'batch', batch.name, () {
                              provider.deleteBatch(batch.id);
                            });
                          }
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  void _showBatchDialog(BuildContext context, [Batch? batch]) {
    final nameController = TextEditingController(text: batch?.name ?? '');
    final studentCountController = TextEditingController(
      text: batch?.studentCount.toString() ?? '30');
    final sectionController = TextEditingController(text: batch?.section ?? 'A');
    final gradeController = TextEditingController(
      text: batch?.grade.toString() ?? '10');
    
    final provider = context.read<AppStateProvider>();
    List<String> selectedSubjects = List.from(batch?.subjects ?? []);

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(batch == null ? 'Add Batch' : 'Edit Batch'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Batch Name'),
                ),
                TextField(
                  controller: studentCountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Student Count'),
                ),
                TextField(
                  controller: sectionController,
                  decoration: const InputDecoration(labelText: 'Section'),
                ),
                TextField(
                  controller: gradeController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Grade'),
                ),
                const SizedBox(height: 16),
                const Text('Subjects:'),
                ...provider.subjects.map((subject) => CheckboxListTile(
                  title: Text(subject.name),
                  value: selectedSubjects.contains(subject.id),
                  onChanged: (value) {
                    setState(() {
                      if (value == true) {
                        selectedSubjects.add(subject.id);
                      } else {
                        selectedSubjects.remove(subject.id);
                      }
                    });
                  },
                )),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isNotEmpty && 
                    int.tryParse(studentCountController.text) != null &&
                    int.tryParse(gradeController.text) != null &&
                    selectedSubjects.isNotEmpty) {
                  
                  final newBatch = Batch(
                    id: batch?.id ?? 'batch_${DateTime.now().millisecondsSinceEpoch}',
                    name: nameController.text,
                    studentCount: int.parse(studentCountController.text),
                    section: sectionController.text,
                    grade: int.parse(gradeController.text),
                    subjects: selectedSubjects,
                  );
                  
                  if (batch == null) {
                    provider.addBatch(newBatch);
                  } else {
                    provider.updateBatch(newBatch);
                  }
                  Navigator.pop(context);
                }
              },
              child: Text(batch == null ? 'Add' : 'Update'),
            ),
          ],
        ),
      ),
    );
  }
}

void _confirmDelete(BuildContext context, String type, String name, VoidCallback onConfirm) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Delete $type'),
      content: Text('Are you sure you want to delete "$name"?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context);
            onConfirm();
          },
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          child: const Text('Delete', style: TextStyle(color: Colors.white)),
        ),
      ],
    ),
  );
}
