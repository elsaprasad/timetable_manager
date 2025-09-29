import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state_provider.dart';
import '../models/timetable_slot.dart';
import '../services/database_service.dart';

class TimetableGrid extends StatelessWidget {
  final int viewType; // 0: Batch, 1: Teacher, 2: Classroom
  final String entityId;

  const TimetableGrid({
    Key? key,
    required this.viewType,
    required this.entityId,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<AppStateProvider>(
      builder: (context, provider, child) {
        List<TimetableSlot> slots;
        String title = '';

        switch (viewType) {
          case 0: // Batch
            slots = provider.getTimetableForBatch(entityId);
            final batch = provider.getBatchById(entityId);
            title = batch?.name ?? 'Unknown Class';
            break;
          case 1: // Teacher
            slots = provider.getTimetableForTeacher(entityId);
            final teacher = provider.getTeacherById(entityId);
            title = teacher?.name ?? 'Unknown Teacher';
            break;
          case 2: // Classroom
            slots = provider.getTimetableForClassroom(entityId);
            final classroom = provider.getClassroomById(entityId);
            title = classroom?.name ?? 'Unknown Classroom';
            break;
          default:
            slots = [];
        }

        final periodsPerDay = DatabaseService.getPeriodsPerDay();
        final workingDays = DatabaseService.getWorkingDays();

        // Create a grid map for quick lookup
        final Map<String, TimetableSlot> slotMap = {};
        for (final slot in slots) {
          slotMap['${slot.day}_${slot.period}'] = slot;
        }

        return Column(
          children: [
            // Title and stats
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.grey.shade50,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '${slots.length} periods scheduled',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    viewType == 0 ? Icons.group : 
                    viewType == 1 ? Icons.person : Icons.room,
                    color: Colors.indigo,
                    size: 32,
                  ),
                ],
              ),
            ),
            // Timetable grid
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SingleChildScrollView(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    child: Table(
                      border: TableBorder.all(color: Colors.grey.shade300),
                      defaultColumnWidth: const FixedColumnWidth(120),
                      children: [
                        // Header row
                        TableRow(
                          decoration: BoxDecoration(color: Colors.indigo.shade50),
                          children: [
                            _buildHeaderCell('Period'),
                            for (int day = 0; day < workingDays; day++)
                              _buildHeaderCell(_getDayName(day)),
                          ],
                        ),
                        // Period rows
                        for (int period = 0; period < periodsPerDay; period++)
                          TableRow(
                            children: [
                              _buildPeriodCell(period + 1),
                              for (int day = 0; day < workingDays; day++)
                                _buildSlotCell(context, slotMap['${day}_$period'], provider),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHeaderCell(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      child: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.bold),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildPeriodCell(int period) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(color: Colors.grey.shade100),
      child: Text(
        period.toString(),
        style: const TextStyle(fontWeight: FontWeight.bold),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildSlotCell(BuildContext context, TimetableSlot? slot, AppStateProvider provider) {
    if (slot == null) {
      return Container(
        height: 80,
        padding: const EdgeInsets.all(4),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: const Center(
            child: Text(
              'Free',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
        ),
      );
    }

    final subject = provider.getSubjectById(slot.subjectId);
    final teacher = provider.getTeacherById(slot.teacherId);
    final classroom = provider.getClassroomById(slot.classroomId);
    final batch = provider.getBatchById(slot.batchId);

    final color = subject != null 
        ? Color(int.parse(subject.color.replaceAll('#', '0xFF')))
        : Colors.blue;

    return Container(
      height: 80,
      padding: const EdgeInsets.all(4),
      child: Container(
        decoration: BoxDecoration(
          color: slot.isSubstitution ? Colors.orange.shade100 : color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: slot.isSubstitution ? Colors.orange : color,
            width: slot.isSubstitution ? 2 : 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (slot.isSubstitution)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                        decoration: BoxDecoration(
                          color: Colors.orange,
                          borderRadius: BorderRadius.circular(2),
                        ),
                        child: const Text(
                          'SUB',
                          style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                        ),
                      ),
                    Text(
                      subject?.code ?? 'N/A',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: color,
                      ),
                    ),
                    if (viewType != 0) // Don't show batch for batch view
                      Text(
                        batch?.name ?? 'N/A',
                        style: const TextStyle(fontSize: 10),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    if (viewType != 1) // Don't show teacher for teacher view
                      Text(
                        teacher?.name.split(' ').last ?? 'N/A',
                        style: const TextStyle(fontSize: 10),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    if (viewType != 2) // Don't show classroom for classroom view
                      Text(
                        classroom?.name ?? 'N/A',
                        style: TextStyle(fontSize: 9, color: Colors.grey[600]),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getDayName(int day) {
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return days[day];
  }
}