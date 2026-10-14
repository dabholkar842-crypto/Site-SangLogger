import 'package:flutter/material.dart';
import '../../models/snag_model.dart';
import '../../models/user_model.dart';
import '../../services/firestore_service.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/snag_card.dart';
import 'add_snag_screen.dart';
import 'snag_detail_screen.dart';
import 'snag_list_screen.dart';

class EngineerDashboard extends StatelessWidget {
  final AppUser engineer;
  final VoidCallback onNavigateToAllSnags;
  final VoidCallback onNavigateToVerification;

  const EngineerDashboard({
    super.key,
    required this.engineer,
    required this.onNavigateToAllSnags,
    required this.onNavigateToVerification,
  });

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF1E40AF);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Site Engineer Dashboard'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Add Snag',
            icon: const Icon(Icons.add_circle_outline, color: primaryBlue),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddSnagScreen(engineer: engineer),
                ),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<List<Snag>>(
        stream: FirestoreService.instance.streamAllSnags(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingWidget(message: 'Calculating live site statistics...');
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Firestore Error: ${snapshot.error}',
                style: const TextStyle(color: Color(0xFFDC2626)),
              ),
            );
          }

          final snags = snapshot.data ?? [];

          // Real counts computed directly from Firestore data
          final totalCount = snags.length;
          final openCount = snags.where((s) => s.isOpen).length;
          final inProgressCount = snags.where((s) => s.isInProgress).length;
          final completedCount = snags.where((s) => s.isCompleted).length;
          final closedCount = snags.where((s) => s.isClosed).length;

          final recentSnags = snags.take(5).toList();

          return RefreshIndicator(
            onRefresh: () async {
              // Streams update automatically
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Role / User Banner
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: primaryBlue,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: primaryBlue.withValues(alpha: 0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.engineering,
                              color: Colors.white, size: 28),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                engineer.roleDisplayLabel,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                engineer.email,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add_photo_alternate,
                              color: Colors.white),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    AddSnagScreen(engineer: engineer),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Real-time Dashboard Statistics
                  const Text(
                    'Inspection Overview',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Top row: Total Snags & Open Snags
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          title: 'Total Snags',
                          count: totalCount,
                          color: const Color(0xFF334155),
                          icon: Icons.list_alt,
                          onTap: onNavigateToAllSnags,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard(
                          title: 'Open Snags',
                          count: openCount,
                          color: const Color(0xFF1D4ED8),
                          icon: Icons.radio_button_unchecked,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => SnagListScreen(
                                  engineer: engineer,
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

                  // Middle row: In Progress & Awaiting Verification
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
                                builder: (_) => SnagListScreen(
                                  engineer: engineer,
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
                          icon: Icons.assignment_turned_in_outlined,
                          badge: completedCount > 0 ? '$completedCount Action' : null,
                          onTap: onNavigateToVerification,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Bottom row: Closed Snags
                  _buildStatCard(
                    title: 'Closed & Verified Snags',
                    count: closedCount,
                    color: const Color(0xFF059669),
                    icon: Icons.check_circle_outline,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SnagListScreen(
                            engineer: engineer,
                            initialStatusFilter: SnagStatus.closed,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),

                  // Pending Action Banner if completed items awaiting verification
                  if (completedCount > 0) ...[
                    InkWell(
                      onTap: onNavigateToVerification,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F3FF),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFDDD6FE)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.warning_amber_rounded,
                                color: Color(0xFF7C3AED), size: 24),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '$completedCount work submission${completedCount > 1 ? "s" : ""} awaiting your review',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF5B21B6),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  const Text(
                                    'Inspect before/after evidence to approve or return for rework.',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: Color(0xFF6D28D9),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.arrow_forward_ios,
                                size: 14, color: Color(0xFF7C3AED)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Recent Snags Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Recent Snags',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      TextButton(
                        onPressed: onNavigateToAllSnags,
                        child: const Text('View All',
                            style: TextStyle(fontSize: 13, color: primaryBlue)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  if (recentSnags.isEmpty) ...[
                    const EmptyStateWidget(
                      icon: Icons.checklist,
                      title: 'No Snags Logged',
                      subtitle: 'Use the button above to log your first site defect.',
                    ),
                  ] else ...[
                    ...recentSnags.map((snag) => SnagCard(
                          snag: snag,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => SnagDetailScreen(
                                  snagId: snag.id,
                                  engineer: engineer,
                                ),
                              ),
                            );
                          },
                        )),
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
    String? badge,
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
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(icon, size: 18, color: color),
                ),
                const Spacer(),
                if (badge != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFDF2F8),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: const Color(0xFFFBCFE8)),
                    ),
                    child: Text(
                      badge,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFBE185D),
                      ),
                    ),
                  ),
              ],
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
