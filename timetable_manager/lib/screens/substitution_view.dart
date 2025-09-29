import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state_provider.dart';
import '../models/timetable_slot.dart';

class SubstitutionView extends StatefulWidget {
  const SubstitutionView({Key? key}) : super(key: key);

  @override
  State<SubstitutionView> createState() => _SubstitutionViewState();
}

class _SubstitutionViewState extends State<SubstitutionView> {
  int _selectedDay = DateTime.now().weekday - 1; // 0-based, Monday = 0

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Substitutions'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (int day = 0; day < 5; day++)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(_getDayName(day)),
                              selected: _selectedDay == day,
                              onSelected: (selected) {
                                if (selected) {
                                  setState(() {
                                    _selectedDay = day;
                                  });
                                }
                              },
                              selectedColor: Colors.white,
                              labelStyle: TextStyle(
                                color: _selectedDay == day ? Colors.orange : Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Consumer<AppStateProvider>(
        builder: (context, provider, child) {
          final daySlots = provider.timetableSlots
              .where((slot) => slot.day == _selectedDay)
              .toList();
          
          daySlots.sort((a, b) => a.period.compareTo(b.period));

          if (daySlots.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.schedule, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'No classes scheduled for ${_getDayName(_selectedDay)}',
                    style: const TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: daySlots.length,
            itemBuilder: (context, index) {
              final slot = daySlots[index];
              return _buildSubstitutionCard(slot, provider);
            },
          );
        },
      ),
    );
  }

  Widget _buildSubstitutionCard(TimetableSlot slot, AppStateProvider provider) {
    final batch = provider.getBatchById(slot.batchId);
    final subject = provider.getSubjectById(slot.subjectId);
    final teacher = provider.getTeacherById(slot.teacherId);
    final classroom = provider.getClassroomById(slot.classroomId);

    if (batch == null || subject == null || teacher == null || classroom == null) {
      return const SizedBox.shrink();
    }

    final isSubstitution = slot.isSubstitution;
    final originalTeacher = slot.originalTeacherId != null 
        ? provider.getTeacherById(slot.originalTeacherId!)
        : null;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: isSubstitution ? 4 : 2,
      color: isSubstitution ? Colors.orange.shade50 : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.indigo,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'Period ${slot.period + 1}',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
                const Spacer(),
                if (isSubstitution)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.orange,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'SUBSTITUTION',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        batch.name,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      Text(subject.name, style: TextStyle(color: Colors.grey[600])),
                      Text(classroom.name, style: TextStyle(color: Colors.grey[600])),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (isSubstitution && originalTeacher != null) ...[
                      Text(
                        'Original: ${originalTeacher.name}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                      Text(
                        'Substitute: ${teacher.name}',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.orange),
                      ),
                    ] else ...[
                      Text(
                        teacher.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (isSubstitution) ...[
                  TextButton.icon(
                    icon: const Icon(Icons.undo),
                    label: const Text('Revert'),
                    onPressed: () => _revertSubstitution(slot, provider),
                  ),
                ] else ...[
                  TextButton.icon(
                    icon: const Icon(Icons.swap_horiz),
                    label: const Text('Create Substitution'),
                    onPressed: () => _showSubstitutionDialog(slot, provider),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showSubstitutionDialog(TimetableSlot slot, AppStateProvider provider) {
    final suggestions = provider.substitutionManager.findSubstituteTeachers(slot);
    
    if (suggestions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No substitute teachers available for this period'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Substitute Teacher'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: suggestions.length,
            itemBuilder: (context, index) {
              final suggestion = suggestions[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: _getPriorityColor(suggestion.priority),
                  child: Text(
                    suggestion.priority.toString(),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
                title: Text(suggestion.teacher.name),
                subtitle: Text(suggestion.reason),
                onTap: () async {
                  Navigator.pop(context);
                  final success = await provider.substitutionManager
                      .createSubstitution(slot, suggestion.teacher);
                  
                  if (success) {
                    await provider.loadAllData();
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Substitution created: ${suggestion.teacher.name}'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  }
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _revertSubstitution(TimetableSlot slot, AppStateProvider provider) async {
    final success = await provider.substitutionManager.revertSubstitution(slot);
    
    if (success) {
      await provider.loadAllData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Substitution reverted successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to revert substitution'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Color _getPriorityColor(int priority) {
    if (priority >= 80) return Colors.green;
    if (priority >= 60) return Colors.orange;
    return Colors.red;
  }

  String _getDayName(int day) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
    return days[day];
  }
}

