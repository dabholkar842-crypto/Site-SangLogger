import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../shared/notifications_screen.dart';
import '../shared/profile_screen.dart';
import 'assigned_tasks_screen.dart';
import 'worker_dashboard.dart';

class WorkerMainScreen extends StatefulWidget {
  final AppUser worker;

  const WorkerMainScreen({super.key, required this.worker});

  @override
  State<WorkerMainScreen> createState() => _WorkerMainScreenState();
}

class _WorkerMainScreenState extends State<WorkerMainScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF1E40AF);

    final screens = [
      WorkerDashboard(
        worker: widget.worker,
        onNavigateToTasks: () => setState(() => _currentIndex = 1),
      ),
      AssignedTasksScreen(worker: widget.worker),
      NotificationsScreen(user: widget.worker),
      ProfileScreen(user: widget.worker),
    ];

    return Scaffold(
      body: screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: primaryBlue,
        unselectedItemColor: const Color(0xFF64748B),
        selectedFontSize: 11,
        unselectedFontSize: 10,
        backgroundColor: Colors.white,
        elevation: 8,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.checklist_outlined),
            activeIcon: Icon(Icons.checklist),
            label: 'My Tasks',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications_none_outlined),
            activeIcon: Icon(Icons.notifications),
            label: 'Alerts',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
