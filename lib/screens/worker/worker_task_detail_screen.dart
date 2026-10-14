import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/snag_model.dart';
import '../../models/user_model.dart';
import '../../services/firestore_service.dart';
import '../../widgets/priority_badge.dart';
import '../../widgets/status_badge.dart';
import 'complete_task_screen.dart';

class WorkerTaskDetailScreen extends StatefulWidget {
  final String snagId;
  final AppUser worker;

  const WorkerTaskDetailScreen({
    super.key,
    required this.snagId,
    required this.worker,
  });

  @override
  State<WorkerTaskDetailScreen> createState() => _WorkerTaskDetailScreenState();
}

class _WorkerTaskDetailScreenState extends State<WorkerTaskDetailScreen> {
  bool _isStartingTask = false;

  Future<void> _handleStartTask(Snag snag) async {
    setState(() => _isStartingTask = true);

    try {
      await FirestoreService.instance.startTask(
        snagId: snag.id,
        workerUid: widget.worker.uid,
        reportingEngineerUid: snag.reportedBy,
        snagTitle: snag.title,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Task started! Status is now In Progress.'),
            backgroundColor: Color(0xFF059669),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to start task: $e'),
            backgroundColor: const Color(0xFFDC2626),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isStartingTask = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF1E40AF);
    final dateFormat = DateFormat('MMM d, yyyy • HH:mm');

    return StreamBuilder<Snag?>(
      stream: FirestoreService.instance.streamSnag(widget.snagId),
      builder: (context, snapshot) {
        final snag = snapshot.data;

        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: AppBar(
            title: Text(snag != null ? '#${snag.shortId}' : 'Task Details'),
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF0F172A),
            elevation: 0,
            centerTitle: true,
          ),
          body: snag == null
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header Card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  '#${snag.shortId}',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                const Spacer(),
                                PriorityBadge(priority: snag.priority),
                                const SizedBox(width: 8),
                                StatusBadge(status: snag.status),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              snag.title,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(Icons.location_on_outlined,
                                    size: 16, color: Colors.grey.shade600),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    '${snag.floor} • ${snag.room} (${snag.location})',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Rejection / Rework reason alert if In Progress with rework
                      if (snag.isInProgress && snag.reworkReason.isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF2F2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFFCA5A5)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.warning_amber_rounded,
                                      size: 20, color: Color(0xFFDC2626)),
                                  SizedBox(width: 8),
                                  Text(
                                    'Corrections Requested by Engineer',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF991B1B),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                snag.reworkReason,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF7F1D1D),
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Before Photo
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Defect Photograph (Before Repair)',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                height: 180,
                                width: double.infinity,
                                color: const Color(0xFFF1F5F9),
                                child: snag.beforePhotoUrl.isNotEmpty
                                    ? Image.network(
                                        snag.beforePhotoUrl,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) =>
                                            const Icon(Icons.broken_image),
                                      )
                                    : const Icon(Icons.image_not_supported),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Description
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Defect Description',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              snag.description,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade800,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // After Photo preview if already submitted
                      if (snag.afterPhotoUrl != null &&
                          snag.afterPhotoUrl!.isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Submitted After-Work Photograph',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                              const SizedBox(height: 10),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  snag.afterPhotoUrl!,
                                  height: 180,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              if (snag.closingRemark.isNotEmpty) ...[
                                const SizedBox(height: 10),
                                Text(
                                  'Your Remark: ${snag.closingRemark}',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Timestamps Card
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Column(
                          children: [
                            _buildInfoRow('Assigned On', dateFormat.format(snag.createdAt)),
                            if (snag.startedAt != null) ...[
                              const Divider(height: 14),
                              _buildInfoRow('Started On', dateFormat.format(snag.startedAt!)),
                            ],
                            if (snag.completedAt != null) ...[
                              const Divider(height: 14),
                              _buildInfoRow('Submitted On', dateFormat.format(snag.completedAt!)),
                            ],
                            if (snag.closedAt != null) ...[
                              const Divider(height: 14),
                              _buildInfoRow('Closed On', dateFormat.format(snag.closedAt!)),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Action Buttons based on status
                      if (snag.isOpen) ...[
                        ElevatedButton.icon(
                          onPressed: _isStartingTask
                              ? null
                              : () => _handleStartTask(snag),
                          icon: _isStartingTask
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor:
                                        AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                )
                              : const Icon(Icons.play_arrow),
                          label: Text(_isStartingTask
                              ? 'Starting Task...'
                              : 'Start This Task'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryBlue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ] else if (snag.isInProgress) ...[
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => CompleteTaskScreen(
                                  snag: snag,
                                  worker: widget.worker,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.camera_alt_outlined),
                          label: Text(snag.reworkReason.isNotEmpty
                              ? 'Resubmit Corrected Work'
                              : 'Complete & Submit Work'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF059669),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ] else if (snag.isCompleted) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F3FF),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFDDD6FE)),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.hourglass_top,
                                  color: Color(0xFF6D28D9), size: 20),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Submitted for verification. Awaiting site engineer inspection.',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF5B21B6),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ] else if (snag.isClosed) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFECFDF5),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFA7F3D0)),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.check_circle,
                                  color: Color(0xFF059669), size: 20),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Task inspected, approved, and closed by Site Engineer.',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF065F46),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
        );
      },
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }
}
