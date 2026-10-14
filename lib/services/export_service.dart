import 'dart:io';
import 'package:csv/csv.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/snag_model.dart';

class ExportService {
  static final DateFormat _dateFormat = DateFormat('yyyy-MM-dd HH:mm');

  /// Generate CSV String from snag list
  static String generateCsv(List<Snag> snags) {
    final List<List<dynamic>> rows = [];

    // Header row
    rows.add([
      'Snag ID',
      'Title',
      'Description',
      'Floor',
      'Room',
      'Location',
      'Priority',
      'Status',
      'Assigned Worker',
      'Reported By',
      'Created Date',
      'Completion Date',
      'Closure Date',
      'Closing Remark',
      'Rework Reason',
    ]);

    // Data rows
    for (final snag in snags) {
      rows.add([
        snag.shortId,
        snag.title,
        snag.description,
        snag.floor,
        snag.room,
        snag.location,
        snag.priority,
        snag.status,
        snag.assignedWorkerLabel,
        snag.reportingEngineerLabel,
        _dateFormat.format(snag.createdAt),
        snag.completedAt != null ? _dateFormat.format(snag.completedAt!) : 'N/A',
        snag.closedAt != null ? _dateFormat.format(snag.closedAt!) : 'N/A',
        snag.closingRemark.isNotEmpty ? snag.closingRemark : 'N/A',
        snag.reworkReason.isNotEmpty ? snag.reworkReason : 'N/A',
      ]);
    }

    return csv.encode(rows);
  }

  /// Generate human-readable Plain Text Report
  static String generatePlainText(List<Snag> snags) {
    final buffer = StringBuffer();
    final now = DateTime.now();

    buffer.writeln('====================================================');
    buffer.writeln('       SITE SNAG & INSPECTION LOGGER - REPORT');
    buffer.writeln('====================================================');
    buffer.writeln('Generated On: ${_dateFormat.format(now)}');
    buffer.writeln('Total Records: ${snags.length}');
    buffer.writeln('Open: ${snags.where((s) => s.isOpen).length}');
    buffer.writeln('In Progress: ${snags.where((s) => s.isInProgress).length}');
    buffer.writeln('Completed (Awaiting Verification): ${snags.where((s) => s.isCompleted).length}');
    buffer.writeln('Closed: ${snags.where((s) => s.isClosed).length}');
    buffer.writeln('====================================================\n');

    for (int i = 0; i < snags.length; i++) {
      final snag = snags[i];
      buffer.writeln('--- [${i + 1}] SNAG: #${snag.shortId} ---');
      buffer.writeln('Title:       ${snag.title}');
      buffer.writeln('Location:    ${snag.floor}, ${snag.room} (${snag.location})');
      buffer.writeln('Priority:    ${snag.priority}');
      buffer.writeln('Status:      ${snag.status}');
      buffer.writeln('Assigned To: ${snag.assignedWorkerLabel}');
      buffer.writeln('Reported By: ${snag.reportingEngineerLabel}');
      buffer.writeln('Created At:  ${_dateFormat.format(snag.createdAt)}');
      if (snag.completedAt != null) {
        buffer.writeln('Completed:   ${_dateFormat.format(snag.completedAt!)}');
      }
      if (snag.closedAt != null) {
        buffer.writeln('Closed At:   ${_dateFormat.format(snag.closedAt!)}');
      }
      if (snag.closingRemark.isNotEmpty) {
        buffer.writeln('Remark:      ${snag.closingRemark}');
      }
      if (snag.reworkReason.isNotEmpty) {
        buffer.writeln('Rework Note: ${snag.reworkReason}');
      }
      buffer.writeln('Defect Note: ${snag.description}');
      buffer.writeln();
    }

    buffer.writeln('====================================================');
    buffer.writeln('End of Inspection Report');
    buffer.writeln('====================================================');

    return buffer.toString();
  }

  /// Share CSV report file via Android Share sheet
  static Future<void> shareCsv(List<Snag> snags) async {
    final csvData = generateCsv(snags);
    final tempDir = await getTemporaryDirectory();
    final fileName = 'site_snags_${DateTime.now().millisecondsSinceEpoch}.csv';
    final file = File('${tempDir.path}/$fileName');
    await file.writeAsString(csvData);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'text/csv')],
        subject: 'Site Snag & Inspection Logger - CSV Report',
      ),
    );
  }

  /// Share plain text report via Android Share sheet
  static Future<void> sharePlainText(List<Snag> snags) async {
    final text = generatePlainText(snags);
    await SharePlus.instance.share(
      ShareParams(
        text: text,
        subject: 'Site Snag & Inspection Logger - Text Report',
      ),
    );
  }
}
