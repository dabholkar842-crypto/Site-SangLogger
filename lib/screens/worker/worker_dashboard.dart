import 'package:flutter/material.dart';
import '../../models/snag_model.dart';
import '../../models/user_model.dart';
import '../../services/firestore_service.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/snag_card.dart';
import 'assigned_tasks_screen.dart';
import 'worker_task_detail_screen.dart';

class WorkerDashboard extends StatelessWidget {
  final AppUser worker;
  final VoidCallback onNavigateToTasks;

  const WorkerDashboard({
    super.key,
    required this.worker,
    required this.onNavigateToTasks,
  });

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF1E40AF);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Worker Task Dashboard'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        elevation: 0,
      ),
      body: StreamBuilder<List<Snag>>(
        stream: FirestoreService.instance.streamWorkerSnags(worker.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingWidget(message: 'Loading assigned tasks...');
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error: ${snapshot.error}',
                style: const TextStyle(color: Color(0xFFDC2626)),
              ),
            );
          }

          final tasks = snapshot.data ?? [];

          final totalAssigned = tasks.length;
          final openCount = tasks.where((t) => t.isOpen).length;
          final inProgressCount = tasks.where((t) => t.isInProgress).length;
          final completedCount = tasks.where((t) => t.isCompleted).length;
          final closedCount = tasks.where((t) => t.isClosed).length;

          final recentTasks = tasks.take(5).toList();

          return RefreshIndicator(
            onRefresh: () async {},
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Worker Identity Banner
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A), // Dark slate
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.handyman,
                              color: Colors.white, size: 28),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                worker.roleDisplayLabel,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                worker.email,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.8),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Counts Grid
                  const Text(
                    'My Task Statistics',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 10),

                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          title: 'Total Assigned',
                          count: totalAssigned,
                          color: const Color(0xFF334155),
                          icon: Icons.assignment_outlined,
                          onTap: onNavigateToTasks,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard(
                          title: 'Open To Start',
                          count: openCount,
                          color: const Color(0xFF1D4ED8),
                          icon: Icons.play_circle_outline,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AssignedTasksScreen(
                                  worker: worker,
                                  initialStatusFilter: SnagStatus.open,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          title: 'In Progress',
                          count: inProgressCount,
                          color: const Color(0xFFD97706),
                          icon: Icons.pending_outlined,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AssignedTasksScreen(
                                  worker: worker,
                                  initialStatusFilter: SnagStatus.inProgress,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard(
                          title: 'Awaiting Verify',
                          count: completedCount,
                          color: const Color(0xFF6D28D9),
                          icon: Icons.hourglass_top,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AssignedTasksScreen(
                                  worker: worker,
                                  initialStatusFilter: SnagStatus.completed,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  _buildStatCard(
                    title: 'Closed & Verified Work',
                    count: closedCount,
                    color: const Color(0xFF059669),
                    icon: Icons.check_circle_outline,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AssignedTasksScreen(
                            worker: worker,
                            initialStatusFilter: SnagStatus.closed,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),

                  // Recent Tasks
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Recent Assigned Tasks',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      TextButton(
                        onPressed: onNavigateToTasks,
                        child: const Text('View All',
                            style: TextStyle(fontSize: 13, color: primaryBlue)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  if (recentTasks.isEmpty) ...[
                    const EmptyStateWidget(
                      icon: Icons.handyman_outlined,
                      title: 'No Assigned Tasks',
                      subtitle: 'When an engineer assigns a snag to your worker ID, it will appear here immediately.',
                    ),
                  ] else ...[
                    ...recentTasks.map(
                      (task) => SnagCard(
                        snag: task,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => WorkerTaskDetailScreen(
                                snagId: task.id,
                                worker: worker,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required int count,
    required Color color,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(height: 12),
            Text(
              count.toString(),
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
