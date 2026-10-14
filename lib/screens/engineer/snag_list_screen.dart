import 'package:flutter/material.dart';
import '../../models/snag_model.dart';
import '../../models/user_model.dart';
import '../../services/firestore_service.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/snag_card.dart';
import 'add_snag_screen.dart';
import 'snag_detail_screen.dart';

class SnagListScreen extends StatefulWidget {
  final AppUser engineer;
  final String? initialStatusFilter;

  const SnagListScreen({
    super.key,
    required this.engineer,
    this.initialStatusFilter,
  });

  @override
  State<SnagListScreen> createState() => _SnagListScreenState();
}

class _SnagListScreenState extends State<SnagListScreen> {
  final _searchController = TextEditingController();

  String _searchQuery = '';
  late String _statusFilter;
  String _priorityFilter = 'All';
  String _floorFilter = 'All';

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
    const primaryBlue = Color(0xFF1E40AF);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Snags & Inspections'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        elevation: 0,
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddSnagScreen(engineer: widget.engineer),
            ),
          );
        },
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_a_photo_outlined),
        label: const Text('New Snag', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // Search & Filter Header Container
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              children: [
                // Search Field
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search title, floor, room, defect location...',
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

                // Status Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildStatusFilterChip('All'),
                      const SizedBox(width: 6),
                      _buildStatusFilterChip(SnagStatus.open),
                      const SizedBox(width: 6),
                      _buildStatusFilterChip(SnagStatus.inProgress),
                      const SizedBox(width: 6),
                      _buildStatusFilterChip(SnagStatus.completed),
                      const SizedBox(width: 6),
                      _buildStatusFilterChip(SnagStatus.closed),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // Priority & Floor Dropdown Filters
                Row(
                  children: [
                    // Priority Filter
                    Expanded(
                      child: Container(
                        height: 38,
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
                            style: const TextStyle(fontSize: 12.5, color: Color(0xFF0F172A)),
                            items: const [
                              DropdownMenuItem(value: 'All', child: Text('Priority: All')),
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
                    ),
                    const SizedBox(width: 10),

                    // Reset Filters if active
                    if (_statusFilter != 'All' || _priorityFilter != 'All' || _searchQuery.isNotEmpty)
                      OutlinedButton.icon(
                        onPressed: () {
                          setState(() {
                            _statusFilter = 'All';
                            _priorityFilter = 'All';
                            _floorFilter = 'All';
                            _searchController.clear();
                          });
                        },
                        icon: const Icon(Icons.filter_alt_off, size: 14),
                        label: const Text('Reset', style: TextStyle(fontSize: 11.5)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.grey.shade700,
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                          minimumSize: const Size(60, 38),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFE2E8F0)),

          // Snags Stream List
          Expanded(
            child: StreamBuilder<List<Snag>>(
              stream: FirestoreService.instance.streamAllSnags(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LoadingWidget(message: 'Loading snags from Firestore...');
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Error: ${snapshot.error}',
                      style: const TextStyle(color: Color(0xFFDC2626)),
                    ),
                  );
                }

                final allSnags = snapshot.data ?? [];

                // Apply client-side filters efficiently
                final filteredSnags = allSnags.where((snag) {
                  // Status filter
                  if (_statusFilter != 'All' && snag.status != _statusFilter) {
                    return false;
                  }

                  // Priority filter
                  if (_priorityFilter != 'All' && snag.priority != _priorityFilter) {
                    return false;
                  }

                  // Floor filter
                  if (_floorFilter != 'All' && snag.floor != _floorFilter) {
                    return false;
                  }

                  // Search query filter (title, description, floor, room, location)
                  if (_searchQuery.isNotEmpty) {
                    final matchTitle = snag.title.toLowerCase().contains(_searchQuery);
                    final matchDesc = snag.description.toLowerCase().contains(_searchQuery);
                    final matchFloor = snag.floor.toLowerCase().contains(_searchQuery);
                    final matchRoom = snag.room.toLowerCase().contains(_searchQuery);
                    final matchLocation = snag.location.toLowerCase().contains(_searchQuery);
                    final matchId = snag.id.toLowerCase().contains(_searchQuery);
                    if (!matchTitle && !matchDesc && !matchFloor && !matchRoom && !matchLocation && !matchId) {
                      return false;
                    }
                  }

                  return true;
                }).toList();

                if (filteredSnags.isEmpty) {
                  return EmptyStateWidget(
                    icon: Icons.search_off_outlined,
                    title: 'No Matching Snags Found',
                    subtitle: allSnags.isEmpty
                        ? 'No snags have been recorded yet. Tap "New Snag" to create the first defect record.'
                        : 'Try adjusting your search criteria or resetting filters.',
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
                  itemCount: filteredSnags.length,
                  itemBuilder: (context, index) {
                    final snag = filteredSnags[index];
                    return SnagCard(
                      snag: snag,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SnagDetailScreen(
                              snagId: snag.id,
                              engineer: widget.engineer,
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

  Widget _buildStatusFilterChip(String status) {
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
        setState(() {
          _statusFilter = selected ? status : 'All';
        });
      },
      selectedColor: primaryBlue.withValues(alpha: 0.12),
      backgroundColor: const Color(0xFFF1F5F9),
      side: BorderSide(
        color: isSelected ? primaryBlue : Colors.transparent,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
    );
  }
}
