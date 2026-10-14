import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../shared/notifications_screen.dart';
import '../shared/profile_screen.dart';
import 'engineer_dashboard.dart';
import 'reports_screen.dart';
import 'snag_list_screen.dart';
import 'verification_screen.dart';

class EngineerMainScreen extends StatefulWidget {
  final AppUser engineer;

  const EngineerMainScreen({super.key, required this.engineer});

  @override
  State<EngineerMainScreen> createState() => _EngineerMainScreenState();
}

class _EngineerMainScreenState extends State<EngineerMainScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF1E40AF);

    final screens = [
      EngineerDashboard(
        engineer: widget.engineer,
        onNavigateToAllSnags: () => setState(() => _currentIndex = 1),
        onNavigateToVerification: () => setState(() => _currentIndex = 2),
      ),
      SnagListScreen(engineer: widget.engineer),
      VerificationScreen(engineer: widget.engineer),
      ReportsScreen(engineer: widget.engineer),
      NotificationsScreen(user: widget.engineer),
      ProfileScreen(user: widget.engineer),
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
            icon: Icon(Icons.format_list_bulleted_outlined),
            activeIcon: Icon(Icons.format_list_bulleted),
            label: 'Snags',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.fact_check_outlined),
            activeIcon: Icon(Icons.fact_check),
            label: 'Verify',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart_outlined),
            activeIcon: Icon(Icons.bar_chart),
            label: 'Reports',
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
