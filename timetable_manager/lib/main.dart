import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/database_service.dart';
import 'providers/app_state_provider.dart';
import 'screens/admin_dashboard.dart';
import 'screens/timetable_view.dart';
import 'screens/substitution_view.dart';
import 'screens/settings_screen.dart';
import 'widgets/custom_widgets.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize database
  await DatabaseService.initialize();
  
  runApp(const TimetableApp());
}

class TimetableApp extends StatelessWidget {
  const TimetableApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => AppStateProvider(),
      child: MaterialApp(
        title: 'Timetable Manager',
        theme: ThemeData(
          primarySwatch: Colors.indigo,
          visualDensity: VisualDensity.adaptivePlatformDensity,
          cardTheme: CardThemeData(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        home: const MainScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({Key? key}) : super(key: key);

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  
  final List<Widget> _screens = [
    const HomeScreen(),
    const AdminDashboard(),
    const TimetableView(),
    const SubstitutionView(),
    const SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    // Initialize app state
    Future.microtask(() => context.read<AppStateProvider>().initialize());
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppStateProvider>(
      builder: (context, provider, child) {
        return LoadingOverlay(
          isLoading: provider.isLoading,
          message: 'Loading...',
          child: Scaffold(
            body: _screens[_selectedIndex],
            bottomNavigationBar: BottomNavigationBar(
              currentIndex: _selectedIndex,
              onTap: (index) {
                setState(() {
                  _selectedIndex = index;
                });
              },
              type: BottomNavigationBarType.fixed,
              selectedItemColor: Colors.indigo,
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.admin_panel_settings),
                  label: 'Admin',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.schedule),
                  label: 'Timetable',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.swap_horiz),
                  label: 'Substitutions',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.settings),
                  label: 'Settings',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Timetable Manager'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Consumer<AppStateProvider>(
        builder: (context, provider, child) {
          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    'Error: ${provider.error}',
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      provider.clearError();
                      provider.initialize();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome card
                Card(
                  color: Colors.indigo.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Welcome to Timetable Manager',
                                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  color: Colors.indigo.shade800,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Manage your school timetable efficiently with automatic generation and substitution features.',
                                style: TextStyle(color: Colors.indigo.shade600),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.school,
                          size: 48,
                          color: Colors.indigo.shade300,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                
                // Statistics
                Text(
                  'Overview',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    StatCard(
                      label: 'Teachers',
                      value: provider.teachers.length.toString(),
                      icon: Icons.person,
                      color: Colors.blue,
                    ),
                    const SizedBox(width: 8),
                    StatCard(
                      label: 'Subjects',
                      value: provider.subjects.length.toString(),
                      icon: Icons.book,
                      color: Colors.green,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    StatCard(
                      label: 'Classrooms',
                      value: provider.classrooms.length.toString(),
                      icon: Icons.room,
                      color: Colors.orange,
                    ),
                    const SizedBox(width: 8),
                    StatCard(
                      label: 'Classes',
                      value: provider.batches.length.toString(),
                      icon: Icons.group,
                      color: Colors.purple,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                
                // Quick actions
                Text(
                  'Quick Actions',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                InfoCard(
                  title: 'Generate New Timetable',
                  value: 'Create optimized schedule',
                  icon: Icons.auto_fix_high,
                  color: Colors.indigo,
                  onTap: () => _generateTimetable(context, provider),
                ),
                const SizedBox(height: 8),
                InfoCard(
                  title: 'View Current Timetable',
                  value: '${provider.timetableSlots.length} periods scheduled',
                  icon: Icons.schedule,
                  color: Colors.blue,
                  onTap: () => _navigateToTab(context, 2),
                ),
                const SizedBox(height: 8),
                InfoCard(
                  title: 'Manage Substitutions',
                  value: 'Handle teacher absences',
                  icon: Icons.swap_horiz,
                  color: Colors.orange,
                  onTap: () => _navigateToTab(context, 3),
                ),
                const SizedBox(height: 8),
                InfoCard(
                  title: 'Admin Dashboard',
                  value: 'Manage school data',
                  icon: Icons.admin_panel_settings,
                  color: Colors.red,
                  onTap: () => _navigateToTab(context, 1),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _generateTimetable(BuildContext context, AppStateProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Generate Timetable'),
        content: const Text(
          'This will generate a new optimized timetable for all classes. '
          'The current timetable will be replaced.\n\nContinue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await provider.generateTimetable();
              
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(success 
                      ? 'Timetable generated successfully!' 
                      : 'Failed to generate timetable. Please check your configuration.'),
                    backgroundColor: success ? Colors.green : Colors.red,
                    duration: const Duration(seconds: 3),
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

  void _navigateToTab(BuildContext context, int tabIndex) {
    final mainState = context.findAncestorStateOfType<_MainScreenState>();
    mainState?.setState(() {
      mainState._selectedIndex = tabIndex;
    });
  }
}
