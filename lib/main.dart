import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'providers/app_state.dart';

import 'screens/login_page.dart';
import 'screens/admin_dashboard.dart';
import 'screens/attendance_tracking.dart';
import 'screens/homepage_domains.dart';
import 'screens/meeting_scheduler.dart';
import 'screens/member_management.dart';
import 'screens/project_submissions.dart';
import 'screens/profile_page.dart';
import 'screens/notifications_page.dart';
import 'screens/activity_log_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://whivrxxzwckwztkmdvbz.supabase.co',
    anonKey: 'sb_publishable_XEFeq-nMGnWGsIPl8zf18w_TqmPE7rp',
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppState()),
      ],
      child: const ProbManagerApp(),
    ),
  );
}

class ProbManagerApp extends StatelessWidget {
  const ProbManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        return MaterialApp(
          title: 'Tech Club',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            colorScheme: const ColorScheme.light(
              primary: Color(0xFFD4AF35), // The primary color from the design
              surface: Color(0xFFF8F7F6),
            ),
            fontFamily: 'Inter',
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFFD4AF35),
              surface: Color(0xFF201D12),
            ),
            fontFamily: 'Inter',
          ),
          themeMode: ThemeMode.system,
          home: appState.isLoggedIn ? const AppNavigationWrapper() : const LoginPage(),
          routes: {
            '/dashboard': (context) => const AppNavigationWrapper(),
            '/profile': (context) => const ProfilePage(),
            '/notifications': (context) => const NotificationsPage(),
            '/activity-log': (context) => const ActivityLogPage(),
            '/meetings': (context) => const MeetingScheduler(),
          },
        );
      },
    );
  }
}

// A simple wrapper to navigate between the placeholders
class AppNavigationWrapper extends StatefulWidget {
  const AppNavigationWrapper({super.key});

  @override
  State<AppNavigationWrapper> createState() => _AppNavigationWrapperState();
}

class _AppNavigationWrapperState extends State<AppNavigationWrapper> {
  final List<Widget> _screens = [
    const AdminDashboard(),
    const HomepageDomains(),
    const ProjectSubmissions(),
    const AttendanceTracking(),
    const MeetingScheduler(),
    const MemberManagement(),
  ];

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    
    return Scaffold(
      body: _screens[appState.selectedTabIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: appState.selectedTabIndex,
        onTap: (index) => appState.setTabIndex(index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.domain), label: 'Domains'),
          BottomNavigationBarItem(icon: Icon(Icons.assignment), label: 'Projects'),
          BottomNavigationBarItem(icon: Icon(Icons.check_circle), label: 'Attendance'),
          BottomNavigationBarItem(icon: Icon(Icons.event), label: 'Meetings'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Members'),
        ],
      ),
    );
  }
}
