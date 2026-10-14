import 'package:flutter/material.dart';
import '../../models/snag_model.dart';
import '../../models/user_model.dart';
import '../../services/firestore_service.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/snag_card.dart';
import 'worker_task_detail_screen.dart';

class AssignedTasksScreen extends StatefulWidget {
  final AppUser worker;
  final String? initialStatusFilter;

  const AssignedTasksScreen({
    super.key,
    required this.worker,
    this.initialStatusFilter,
  });

  @override
  State<AssignedTasksScreen> createState() => _AssignedTasksScreenState();
}

class _AssignedTasksScreenState extends State<AssignedTasksScreen> {
  final _searchController = TextEditingController();

  String _searchQuery = '';
  late String _statusFilter;
  String _priorityFilter = 'All';

  @override
  void initState() {
    super.initState();
    _statusFilter = widget.initialStatusFilter ?? 'All';
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('My Assigned Tasks'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Filter & Search bar
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search my tasks by title, floor, room...',
                    hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                    prefixIcon: const Icon(Icons.search, size: 20),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () => _searchController.clear(),
                          )
                        : null,
                    fillColor: const Color(0xFFF1F5F9),
                    filled: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Status Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildChip('All'),
                      const SizedBox(width: 6),
                      _buildChip(SnagStatus.open),
                      const SizedBox(width: 6),
                      _buildChip(SnagStatus.inProgress),
                      const SizedBox(width: 6),
                      _buildChip(SnagStatus.completed),
                      const SizedBox(width: 6),
                      _buildChip(SnagStatus.closed),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // Priority dropdown
                Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _priorityFilter,
                      isExpanded: true,
                      icon: const Icon(Icons.keyboard_arrow_down, size: 18),
                      style: const TextStyle(fontSize: 12, color: Color(0xFF0F172A)),
                      items: const [
                        DropdownMenuItem(value: 'All', child: Text('Priority: All Priorities')),
                        DropdownMenuItem(value: SnagPriority.high, child: Text('High Priority')),
                        DropdownMenuItem(value: SnagPriority.medium, child: Text('Medium Priority')),
                        DropdownMenuItem(value: SnagPriority.low, child: Text('Low Priority')),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _priorityFilter = val);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFE2E8F0)),

          // Stream of tasks assigned strictly to this worker
          Expanded(
            child: StreamBuilder<List<Snag>>(
              stream: FirestoreService.instance.streamWorkerSnags(widget.worker.uid),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LoadingWidget(message: 'Loading your assigned tasks...');
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Error loading tasks: ${snapshot.error}',
                      style: const TextStyle(color: Color(0xFFDC2626)),
                    ),
                  );
                }

                final tasks = snapshot.data ?? [];

                final filtered = tasks.where((t) {
                  if (_statusFilter != 'All' && t.status != _statusFilter) return false;
                  if (_priorityFilter != 'All' && t.priority != _priorityFilter) return false;
                  if (_searchQuery.isNotEmpty) {
                    final matchTitle = t.title.toLowerCase().contains(_searchQuery);
                    final matchFloor = t.floor.toLowerCase().contains(_searchQuery);
                    final matchRoom = t.room.toLowerCase().contains(_searchQuery);
                    final matchLoc = t.location.toLowerCase().contains(_searchQuery);
                    if (!matchTitle && !matchFloor && !matchRoom && !matchLoc) return false;
                  }
                  return true;
                }).toList();

                if (filtered.isEmpty) {
                  return EmptyStateWidget(
                    icon: Icons.task_outlined,
                    title: 'No Tasks Found',
                    subtitle: tasks.isEmpty
                        ? 'You do not have any tasks assigned yet. When an engineer assigns a snag to you, it will appear here.'
                        : 'No tasks match your selected filters.',
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final task = filtered[index];
                    return SnagCard(
                      snag: task,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => WorkerTaskDetailScreen(
                              snagId: task.id,
                              worker: widget.worker,
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChip(String status) {
    final isSelected = _statusFilter == status;
    const primaryBlue = Color(0xFF1E40AF);

    return FilterChip(
      label: Text(
        status,
        style: TextStyle(
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          color: isSelected ? primaryBlue : const Color(0xFF334155),
        ),
      ),
      selected: isSelected,
      onSelected: (selected) {
        setState(() => _statusFilter = selected ? status : 'All');
      },
      selectedColor: primaryBlue.withValues(alpha: 0.12),
      backgroundColor: const Color(0xFFF1F5F9),
      side: BorderSide(color: isSelected ? primaryBlue : Colors.transparent),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
    );
  }
}
