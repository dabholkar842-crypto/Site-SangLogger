import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/snag_model.dart';
import '../../models/user_model.dart';
import '../../services/firestore_service.dart';
import '../../widgets/priority_badge.dart';
import '../../widgets/status_badge.dart';
import 'assignment_screen.dart';

class SnagDetailScreen extends StatelessWidget {
  final String snagId;
  final AppUser engineer;

  const SnagDetailScreen({
    super.key,
    required this.snagId,
    required this.engineer,
  });

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF1E40AF);
    final dateFormat = DateFormat('MMM d, yyyy • HH:mm');

    return StreamBuilder<Snag?>(
      stream: FirestoreService.instance.streamSnag(snagId),
      builder: (context, snapshot) {
        final snag = snapshot.data;

        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: AppBar(
            title: Text(snag != null ? '#${snag.shortId}' : 'Snag Details'),
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF0F172A),
            elevation: 0,
            actions: [
              if (snag != null && !snag.isClosed)
                IconButton(
                  tooltip: 'Assign / Reassign Worker',
                  icon: const Icon(Icons.person_add_alt_1_outlined, color: primaryBlue),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AssignmentScreen(
                          snag: snag,
                          engineerUid: engineer.uid,
                        ),
                      ),
                    );
                  },
                ),
            ],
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
                                  'SNAG ID: #${snag.shortId}',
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
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(Icons.location_on,
                                    size: 16, color: Colors.grey.shade600),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    '${snag.floor} • ${snag.room} • ${snag.location}',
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

                      // Photographs Section (Before and After)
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
                              'Inspection Photographs',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'BEFORE PHOTOGRAPH',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFFDC2626),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      _buildImageContainer(
                                        context,
                                        snag.beforePhotoUrl,
                                        'Before Photograph',
                                      ),
                                    ],
                                  ),
                                ),
                                if (snag.afterPhotoUrl != null &&
                                    snag.afterPhotoUrl!.isNotEmpty) ...[
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'AFTER PHOTOGRAPH',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF059669),
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        _buildImageContainer(
                                          context,
                                          snag.afterPhotoUrl!,
                                          'After Photograph',
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Defect Description Card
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
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              snag.description,
                              style: TextStyle(
                                fontSize: 13.5,
                                color: Colors.grey.shade800,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Completion & Verification Notes
                      if (snag.closingRemark.isNotEmpty ||
                          snag.reworkReason.isNotEmpty) ...[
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
                                'Inspection & Rectification Notes',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                              const SizedBox(height: 10),
                              if (snag.closingRemark.isNotEmpty) ...[
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF0FDF4),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                        color: const Color(0xFFBBF7D0)),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Completion / Closing Remark:',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF15803D),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        snag.closingRemark,
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          color: Color(0xFF14532D),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),
                              ],
                              if (snag.reworkReason.isNotEmpty) ...[
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFEF2F2),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                        color: const Color(0xFFFECACA)),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Rework / Rejection Reason:',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFFB91C1C),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        snag.reworkReason,
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          color: Color(0xFF7F1D1D),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Meta Information Card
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
                              'Assignment & Audit Trail',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 12),
                            _buildMetaRow(
                              'Assigned To',
                              snag.assignedWorkerLabel,
                              Icons.handyman_outlined,
                            ),
                            const Divider(height: 16),
                            _buildMetaRow(
                              'Reported By',
                              snag.reportingEngineerLabel,
                              Icons.engineering_outlined,
                            ),
                            const Divider(height: 16),
                            _buildMetaRow(
                              'Created On',
                              dateFormat.format(snag.createdAt),
                              Icons.calendar_today_outlined,
                            ),
                            if (snag.startedAt != null) ...[
                              const Divider(height: 16),
                              _buildMetaRow(
                                'Work Started',
                                dateFormat.format(snag.startedAt!),
                                Icons.play_arrow_outlined,
                              ),
                            ],
                            if (snag.completedAt != null) ...[
                              const Divider(height: 16),
                              _buildMetaRow(
                                'Completed On',
                                dateFormat.format(snag.completedAt!),
                                Icons.assignment_turned_in_outlined,
                              ),
                            ],
                            if (snag.closedAt != null) ...[
                              const Divider(height: 16),
                              _buildMetaRow(
                                'Closed On',
                                dateFormat.format(snag.closedAt!),
                                Icons.check_circle_outline,
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Reassign Action
                      if (!snag.isClosed) ...[
                        OutlinedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AssignmentScreen(
                                  snag: snag,
                                  engineerUid: engineer.uid,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.person_add_alt_1_outlined,
                              size: 18),
                          label: Text(snag.assignedTo.isEmpty
                              ? 'Assign Worker'
                              : 'Reassign Worker'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: primaryBlue,
                            side: const BorderSide(color: primaryBlue),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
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

  Widget _buildImageContainer(
      BuildContext context, String url, String title) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 140,
        color: const Color(0xFFF1F5F9),
        child: url.isNotEmpty
            ? Image.network(
                url,
                fit: BoxFit.cover,
                width: double.infinity,
                errorBuilder: (context, error, stackTrace) => const Center(
                  child: Icon(Icons.broken_image, color: Colors.grey),
                ),
              )
            : const Center(child: Icon(Icons.image_not_supported)),
      ),
    );
  }

  Widget _buildMetaRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 16, color: const Color(0xFF64748B)),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
        ),
      ],
    );
  }
}
