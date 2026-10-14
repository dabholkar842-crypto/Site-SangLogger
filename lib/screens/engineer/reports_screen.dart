import 'package:flutter/material.dart';
import '../../models/snag_model.dart';
import '../../models/user_model.dart';
import '../../services/export_service.dart';
import '../../services/firestore_service.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/priority_badge.dart';
import '../../widgets/status_badge.dart';

class ReportsScreen extends StatefulWidget {
  final AppUser engineer;

  const ReportsScreen({super.key, required this.engineer});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String _statusFilter = 'All';
  String _priorityFilter = 'All';
  bool _isExporting = false;

  Future<void> _handleExportCsv(List<Snag> snags) async {
    if (snags.isEmpty) return;
    setState(() => _isExporting = true);

    try {
      await ExportService.shareCsv(snags);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to export CSV: $e'),
            backgroundColor: const Color(0xFFDC2626),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  Future<void> _handleExportPlainText(List<Snag> snags) async {
    if (snags.isEmpty) return;
    setState(() => _isExporting = true);

    try {
      await ExportService.sharePlainText(snags);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to export text report: $e'),
            backgroundColor: const Color(0xFFDC2626),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF1E40AF);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Inspection Reports'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        elevation: 0,
        centerTitle: true,
      ),
      body: StreamBuilder<List<Snag>>(
        stream: FirestoreService.instance.streamAllSnags(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingWidget(message: 'Generating report records...');
          }

          final allSnags = snapshot.data ?? [];

          final filteredSnags = allSnags.where((s) {
            if (_statusFilter != 'All' && s.status != _statusFilter) return false;
            if (_priorityFilter != 'All' && s.priority != _priorityFilter) return false;
            return true;
          }).toList();

          return Column(
            children: [
              // Filter controls & Summary Header
              Container(
                color: Colors.white,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Summary metrics banner
                    Row(
                      children: [
                        _buildMetricChip('Total', allSnags.length, Colors.blueGrey),
                        const SizedBox(width: 8),
                        _buildMetricChip(
                          'Open',
                          allSnags.where((s) => s.isOpen).length,
                          const Color(0xFF1D4ED8),
                        ),
                        const SizedBox(width: 8),
                        _buildMetricChip(
                          'Pending',
                          allSnags.where((s) => s.isCompleted).length,
                          const Color(0xFF6D28D9),
                        ),
                        const SizedBox(width: 8),
                        _buildMetricChip(
                          'Closed',
                          allSnags.where((s) => s.isClosed).length,
                          const Color(0xFF047857),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Filter selectors
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _statusFilter,
                            decoration: InputDecoration(
                              labelText: 'Status Filter',
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 8),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            items: const [
                              DropdownMenuItem(value: 'All', child: Text('All Statuses')),
                              DropdownMenuItem(value: SnagStatus.open, child: Text('Open')),
                              DropdownMenuItem(value: SnagStatus.inProgress, child: Text('In Progress')),
                              DropdownMenuItem(value: SnagStatus.completed, child: Text('Completed')),
                              DropdownMenuItem(value: SnagStatus.closed, child: Text('Closed')),
                            ],
                            onChanged: (val) {
                              if (val != null) setState(() => _statusFilter = val);
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _priorityFilter,
                            decoration: InputDecoration(
                              labelText: 'Priority Filter',
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 8),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            items: const [
                              DropdownMenuItem(value: 'All', child: Text('All Priorities')),
                              DropdownMenuItem(value: SnagPriority.high, child: Text('High')),
                              DropdownMenuItem(value: SnagPriority.medium, child: Text('Medium')),
                              DropdownMenuItem(value: SnagPriority.low, child: Text('Low')),
                            ],
                            onChanged: (val) {
                              if (val != null) setState(() => _priorityFilter = val);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Export Buttons
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: (_isExporting || filteredSnags.isEmpty)
                                ? null
                                : () => _handleExportCsv(filteredSnags),
                            icon: const Icon(Icons.table_view_outlined, size: 16),
                            label: const Text('Export CSV'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryBlue,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: (_isExporting || filteredSnags.isEmpty)
                                ? null
                                : () => _handleExportPlainText(filteredSnags),
                            icon: const Icon(Icons.description_outlined, size: 16),
                            label: const Text('Export Text'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: primaryBlue,
                              side: const BorderSide(color: primaryBlue),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, thickness: 1, color: Color(0xFFE2E8F0)),

              // Records Preview List
              Expanded(
                child: filteredSnags.isEmpty
                    ? const EmptyStateWidget(
                        icon: Icons.assessment_outlined,
                        title: 'No Snags to Export',
                        subtitle: 'No records match the selected status and priority filters.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: filteredSnags.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final snag = filteredSnags[index];

                          return Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            child: Row(
                              children: [
                                Text(
                                  '#${index + 1}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey.shade400,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        snag.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF0F172A),
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        '${snag.floor} • ${snag.room} (${snag.location})',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                PriorityBadge(priority: snag.priority),
                                const SizedBox(width: 6),
                                StatusBadge(status: snag.status, compact: true),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMetricChip(String label, int count, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Column(
          children: [
            Text(
              count.toString(),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
