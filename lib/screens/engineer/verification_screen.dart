import 'package:flutter/material.dart';
import '../../models/snag_model.dart';
import '../../models/user_model.dart';
import '../../services/firestore_service.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/priority_badge.dart';
import '../../widgets/status_badge.dart';

class VerificationScreen extends StatelessWidget {
  final AppUser engineer;

  const VerificationScreen({super.key, required this.engineer});

  void _showVerificationActionDialog(
    BuildContext context,
    Snag snag,
    bool isApprove,
  ) {
    final textController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: Text(
          isApprove ? 'Approve & Close Snag' : 'Reject & Request Corrections',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: isApprove ? const Color(0xFF059669) : const Color(0xFFDC2626),
          ),
        ),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isApprove
                    ? 'Confirm that the rectification satisfies site specifications. You may add an optional closing remark.'
                    : 'Specify the defect reasons and corrective actions required by the worker.',
                style: TextStyle(fontSize: 12.5, color: Colors.grey.shade700),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: textController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: isApprove
                      ? 'Closing remark (optional)'
                      : 'Detailed rework reason (required)',
                  fillColor: const Color(0xFFF8FAFC),
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                ),
                validator: (val) {
                  if (!isApprove && (val == null || val.trim().isEmpty)) {
                    return 'A rework reason is mandatory to reject work.';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: TextStyle(color: Colors.grey.shade600)),
          ),
          ElevatedButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              Navigator.pop(ctx);

              try {
                if (isApprove) {
                  await FirestoreService.instance.approveAndCloseSnag(
                    snagId: snag.id,
                    engineerUid: engineer.uid,
                    closingRemark: textController.text,
                    workerUid: snag.assignedTo,
                    snagTitle: snag.title,
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Snag approved and closed.'),
                        backgroundColor: Color(0xFF059669),
                      ),
                    );
                  }
                } else {
                  await FirestoreService.instance.rejectWork(
                    snagId: snag.id,
                    engineerUid: engineer.uid,
                    reworkReason: textController.text,
                    workerUid: snag.assignedTo,
                    snagTitle: snag.title,
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Corrections requested. Task returned to In Progress.'),
                        backgroundColor: Color(0xFFDC2626),
                      ),
                    );
                  }
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Action failed: $e'),
                      backgroundColor: const Color(0xFFDC2626),
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: isApprove ? const Color(0xFF059669) : const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Text(isApprove ? 'Approve' : 'Reject'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Verification Queue'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        elevation: 0,
        centerTitle: true,
      ),
      body: StreamBuilder<List<Snag>>(
        stream: FirestoreService.instance.streamAllSnags(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingWidget(message: 'Loading pending verifications...');
          }

          final allSnags = snapshot.data ?? [];
          final pendingSnags =
              allSnags.where((s) => s.status == SnagStatus.completed).toList();

          if (pendingSnags.isEmpty) {
            return const EmptyStateWidget(
              icon: Icons.fact_check_outlined,
              title: 'No Snags Awaiting Verification',
              subtitle: 'When workers complete assigned tasks and upload completion evidence, they will appear here for review.',
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: pendingSnags.length,
            separatorBuilder: (_, _) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final snag = pendingSnags[index];

              return Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: Colors.grey.shade200, width: 1.2),
                ),
                color: Colors.white,
                clipBehavior: Clip.antiAlias,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Row
                      Row(
                        children: [
                          Text(
                            '#${snag.shortId}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const Spacer(),
                          PriorityBadge(priority: snag.priority),
                          const SizedBox(width: 6),
                          StatusBadge(status: snag.status, compact: true),
                        ],
                      ),
                      const SizedBox(height: 8),

                      Text(
                        snag.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 4),

                      Text(
                        'Location: ${snag.floor}, ${snag.room} (${snag.location})',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                      ),
                      const SizedBox(height: 6),

                      Text(
                        'Assigned Worker: ${snag.assignedWorkerLabel}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1E40AF),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Before and After Photographs Comparison
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'BEFORE REPAIR',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFDC2626),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    height: 120,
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
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'AFTER REPAIR',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF059669),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    height: 120,
                                    width: double.infinity,
                                    color: const Color(0xFFF1F5F9),
                                    child: (snag.afterPhotoUrl != null &&
                                            snag.afterPhotoUrl!.isNotEmpty)
                                        ? Image.network(
                                            snag.afterPhotoUrl!,
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, error, stackTrace) =>
                                                const Icon(Icons.broken_image),
                                          )
                                        : const Center(
                                            child: Text('No After Photo',
                                                style: TextStyle(fontSize: 11)),
                                          ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Worker Completion Remark
                      Container(
                        padding: const EdgeInsets.all(10),
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Worker Remark:',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF475569),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              snag.closingRemark.isNotEmpty
                                  ? snag.closingRemark
                                  : 'No remark submitted.',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Actions: Approve vs Reject
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _showVerificationActionDialog(
                                  context, snag, false),
                              icon: const Icon(Icons.close,
                                  size: 16, color: Color(0xFFDC2626)),
                              label: const Text(
                                'Reject & Rework',
                                style: TextStyle(
                                  color: Color(0xFFDC2626),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Color(0xFFFCA5A5)),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _showVerificationActionDialog(
                                  context, snag, true),
                              icon: const Icon(Icons.check, size: 16),
                              label: const Text(
                                'Approve & Close',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF059669),
                                foregroundColor: Colors.white,
                                elevation: 0,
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
              );
            },
          );
        },
      ),
    );
  }
}
