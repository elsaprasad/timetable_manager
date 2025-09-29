import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state_provider.dart';
import '../widgets/timetable_grid.dart';

class TimetableView extends StatefulWidget {
  const TimetableView({Key? key}) : super(key: key);

  @override
  State<TimetableView> createState() => _TimetableViewState();
}

class _TimetableViewState extends State<TimetableView> {
  int _selectedViewType = 0; // 0: Batch, 1: Teacher, 2: Classroom
  String? _selectedId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Timetable View'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(100),
          child: Column(
            children: [
              // View type selector
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: SegmentedButton<int>(
                        segments: const [
                          ButtonSegment(value: 0, label: Text('Classes'), icon: Icon(Icons.group)),
                          ButtonSegment(value: 1, label: Text('Teachers'), icon: Icon(Icons.person)),
                          ButtonSegment(value: 2, label: Text('Rooms'), icon: Icon(Icons.room)),
                        ],
                        selected: {_selectedViewType},
                        onSelectionChanged: (Set<int> selection) {
                          setState(() {
                            _selectedViewType = selection.first;
                            _selectedId = null; // Reset selection
                          });
                        },
                        style: SegmentedButton.styleFrom(
                          selectedBackgroundColor: Colors.white,
                          selectedForegroundColor: Colors.indigo,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              // Entity selector
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildEntitySelector(),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
      body: _selectedId == null 
        ? const Center(
            child: Text('Select an item to view timetable', 
                       style: TextStyle(fontSize: 16, color: Colors.grey)),
          )
        : TimetableGrid(
            viewType: _selectedViewType,
            entityId: _selectedId!,
          ),
    );
  }

  Widget _buildEntitySelector() {
    return Consumer<AppStateProvider>(
      builder: (context, provider, child) {
        List<DropdownMenuItem<String>> items = [];
        String hint = '';

        switch (_selectedViewType) {
          case 0: // Batches
            hint = 'Select a class';
            items = provider.batches.map((batch) => DropdownMenuItem(
              value: batch.id,
              child: Text(batch.name),
            )).toList();
            break;
          case 1: // Teachers
            hint = 'Select a teacher';
            items = provider.teachers.map((teacher) => DropdownMenuItem(
              value: teacher.id,
              child: Text(teacher.name),
            )).toList();
            break;
          case 2: // Classrooms
            hint = 'Select a classroom';
            items = provider.classrooms.map((classroom) => DropdownMenuItem(
              value: classroom.id,
              child: Text(classroom.name),
            )).toList();
            break;
        }

        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedId,
              hint: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(hint),
              ),
              isExpanded: true,
              items: items,
              onChanged: (value) {
                setState(() {
                  _selectedId = value;
                });
              },
            ),
          ),
        );
      },
    );
  }
}
