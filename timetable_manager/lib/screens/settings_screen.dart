import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart'; // Add this import
import '../services/database_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _schoolNameController;
  late TextEditingController _periodsController;
  late TextEditingController _workingDaysController;

  @override
  void initState() {
    super.initState();
    _schoolNameController = TextEditingController();
    _periodsController = TextEditingController();
    _workingDaysController = TextEditingController();
    _loadSettings();
  }

  void _loadSettings() {
    _schoolNameController.text = DatabaseService.getSetting<String>('schoolName') ?? 'Demo High School';
    _periodsController.text = DatabaseService.getPeriodsPerDay().toString();
    _workingDaysController.text = DatabaseService.getWorkingDays().toString();
  }

  @override
  void dispose() {
    _schoolNameController.dispose();
    _periodsController.dispose();
    _workingDaysController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveSettings,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSection(
            title: 'School Information',
            icon: Icons.school,
            children: [
              TextField(
                controller: _schoolNameController,
                decoration: const InputDecoration(
                  labelText: 'School Name',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildSection(
            title: 'Timetable Configuration',
            icon: Icons.schedule,
            children: [
              TextField(
                controller: _periodsController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Periods per Day',
                  border: OutlineInputBorder(),
                  helperText: 'Number of periods in a school day',
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _workingDaysController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Working Days per Week',
                  border: OutlineInputBorder(),
                  helperText: 'Number of school days in a week (usually 5)',
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildSection(
            title: 'Data Management',
            icon: Icons.storage,
            children: [
              ListTile(
                leading: const Icon(Icons.download),
                title: const Text('Export Data'),
                subtitle: const Text('Export all school data to a file'),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Export feature coming soon!')),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.upload),
                title: const Text('Import Data'),
                subtitle: const Text('Import school data from a file'),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Import feature coming soon!')),
                  );
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.delete_forever, color: Colors.red),
                title: const Text('Clear All Data', style: TextStyle(color: Colors.red)),
                subtitle: const Text('Delete all timetable data (irreversible)'),
                onTap: _confirmClearData,
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildSection(
            title: 'About',
            icon: Icons.info,
            children: [
              const ListTile(
                leading: Icon(Icons.info_outline),
                title: Text('Version'),
                subtitle: Text('1.0.0'),
              ),
              const ListTile(
                leading: Icon(Icons.code),
                title: Text('Developer'),
                subtitle: Text('Flutter Timetable App'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.teal),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  void _saveSettings() async {
    try {
      await DatabaseService.saveSetting('schoolName', _schoolNameController.text);
      await DatabaseService.saveSetting('periodsPerDay', int.parse(_periodsController.text));
      await DatabaseService.saveSetting('workingDays', int.parse(_workingDaysController.text));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Settings saved successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving settings: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _confirmClearData() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Data'),
        content: const Text(
          'This will permanently delete all teachers, subjects, classrooms, batches, and timetable data. This action cannot be undone.\n\nAre you sure?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _clearAllData();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete All Data', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _clearAllData() async {
    try {
      // Clear all boxes
      await Hive.box('teachers').clear();
      await Hive.box('subjects').clear();
      await Hive.box('classrooms').clear();
      await Hive.box('batches').clear();
      await Hive.box('timetable').clear();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('All data cleared successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error clearing data: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}