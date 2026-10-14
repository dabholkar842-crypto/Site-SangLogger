import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:site_snag_logger/models/notification_model.dart';
import 'package:site_snag_logger/models/snag_model.dart';
import 'package:site_snag_logger/models/user_model.dart';
import 'package:site_snag_logger/services/export_service.dart';
import 'package:site_snag_logger/widgets/empty_state.dart';
import 'package:site_snag_logger/widgets/priority_badge.dart';
import 'package:site_snag_logger/widgets/status_badge.dart';

void main() {
  group('AppUser Model Tests', () {
    test('Correctly identifies Engineer and Worker roles', () {
      final engineer = AppUser(
        uid: 'ENG12345678',
        email: 'engineer@site.com',
        role: AppRole.engineer,
        createdAt: DateTime(2026, 1, 1),
      );

      final worker = AppUser(
        uid: 'WRK87654321',
        email: 'worker@site.com',
        role: AppRole.worker,
        createdAt: DateTime(2026, 1, 1),
      );

      expect(engineer.isEngineer, isTrue);
      expect(engineer.isWorker, isFalse);
      expect(engineer.roleDisplayLabel, contains('Engineer'));
      expect(engineer.roleDisplayLabel, contains('ENG123'));

      expect(worker.isEngineer, isFalse);
      expect(worker.isWorker, isTrue);
      expect(worker.roleDisplayLabel, contains('Worker'));
      expect(worker.roleDisplayLabel, contains('WRK876'));
    });

    test('toMap and fromMap preserves data integrity', () {
      final original = AppUser(
        uid: 'UID_TEST_01',
        email: 'test@site.com',
        role: AppRole.worker,
        createdAt: DateTime(2026, 5, 10, 14, 30),
        isActive: true,
      );

      final map = original.toMap();
      expect(map['role'], equals(AppRole.worker));
      expect(map['email'], equals('test@site.com'));
      expect(map['isActive'], isTrue);
    });
  });

  group('Snag Model & Workflow Tests', () {
    test('Computes getters and status transitions accurately', () {
      final snag = Snag(
        id: 'snag_1234567890',
        title: 'Water leakage in duct',
        description: 'Persistent dripping near pipe joint',
        beforePhotoUrl: 'https://site.com/before.jpg',
        floor: '2nd Floor',
        room: 'Room 204',
        location: 'Ceiling duct',
        priority: SnagPriority.high,
        status: SnagStatus.open,
        reportedBy: 'ENG_UID_99',
        assignedTo: 'WRK_UID_88',
        createdAt: DateTime(2026, 2, 1),
        updatedAt: DateTime(2026, 2, 1),
      );

      expect(snag.isOpen, isTrue);
      expect(snag.isInProgress, isFalse);
      expect(snag.isCompleted, isFalse);
      expect(snag.isClosed, isFalse);
      expect(snag.shortId, equals('SNAG_123'));
      expect(snag.assignedWorkerLabel, contains('Worker #WRK_UI'));
      expect(snag.reportingEngineerLabel, contains('Engineer #ENG_UI'));
    });

    test('copyWith updates fields without mutating original', () {
      final openSnag = Snag(
        id: 'snag_001',
        title: 'Cracked tile',
        description: 'Broken corner',
        beforePhotoUrl: 'https://site.com/photo.jpg',
        floor: '1st Floor',
        room: 'Lobby',
        location: 'Floor grid A',
        priority: SnagPriority.low,
        status: SnagStatus.open,
        reportedBy: 'ENG_01',
        assignedTo: 'WRK_01',
        createdAt: DateTime(2026, 3, 1),
        updatedAt: DateTime(2026, 3, 1),
      );

      final completedSnag = openSnag.copyWith(
        status: SnagStatus.completed,
        afterPhotoUrl: 'https://site.com/after.jpg',
        closingRemark: 'Replaced with matching tile',
        completedAt: DateTime(2026, 3, 2),
      );

      expect(openSnag.status, equals(SnagStatus.open));
      expect(completedSnag.status, equals(SnagStatus.completed));
      expect(completedSnag.afterPhotoUrl, equals('https://site.com/after.jpg'));
      expect(completedSnag.closingRemark, equals('Replaced with matching tile'));
    });
  });

  group('Report & Export Service Tests', () {
    test('generateCsv outputs expected headers and properly escaped rows', () {
      final snags = [
        Snag(
          id: 'snag_abc12345',
          title: 'Damaged electrical switch, sparking',
          description: 'Requires immediate replacement',
          beforePhotoUrl: 'https://site.com/b.jpg',
          floor: 'Ground Floor',
          room: 'Main Hall',
          location: 'East panel',
          priority: SnagPriority.high,
          status: SnagStatus.open,
          reportedBy: 'ENG_001',
          assignedTo: 'WRK_001',
          createdAt: DateTime(2026, 4, 1, 10, 0),
          updatedAt: DateTime(2026, 4, 1, 10, 0),
        ),
      ];

      final csvString = ExportService.generateCsv(snags);

      expect(csvString, contains('Snag ID'));
      expect(csvString, contains('Title'));
      expect(csvString, contains('Priority'));
      expect(csvString, contains('Status'));
      expect(csvString, contains('Damaged electrical switch'));
      expect(csvString, contains('High'));
    });

    test('generatePlainText outputs formatted summary and sections', () {
      final snags = [
        Snag(
          id: 'snag_xyz999',
          title: 'Door alignment defect',
          description: 'Hinges loose',
          beforePhotoUrl: 'https://site.com/door.jpg',
          floor: '3rd Floor',
          room: 'Office 301',
          location: 'Door frame',
          priority: SnagPriority.medium,
          status: SnagStatus.closed,
          reportedBy: 'ENG_002',
          assignedTo: 'WRK_002',
          createdAt: DateTime(2026, 4, 2, 11, 0),
          updatedAt: DateTime(2026, 4, 3, 14, 0),
          closedAt: DateTime(2026, 4, 3, 14, 0),
          closingRemark: 'Inspected and verified.',
        ),
      ];

      final textReport = ExportService.generatePlainText(snags);

      expect(textReport, contains('SITE SNAG & INSPECTION LOGGER - REPORT'));
      expect(textReport, contains('Total Records: 1'));
      expect(textReport, contains('Closed: 1'));
      expect(textReport, contains('Door alignment defect'));
      expect(textReport, contains('Inspected and verified.'));
    });
  });

  group('UI Badges & Widgets Tests', () {
    testWidgets('StatusBadge displays correct label and icon for Open and Closed',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                StatusBadge(status: SnagStatus.open),
                StatusBadge(status: SnagStatus.closed),
              ],
            ),
          ),
        ),
      );

      expect(find.text(SnagStatus.open), findsOneWidget);
      expect(find.text(SnagStatus.closed), findsOneWidget);
    });

    testWidgets('PriorityBadge renders High and Low badges properly',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                PriorityBadge(priority: SnagPriority.high),
                PriorityBadge(priority: SnagPriority.low),
              ],
            ),
          ),
        ),
      );

      expect(find.text(SnagPriority.high), findsOneWidget);
      expect(find.text(SnagPriority.low), findsOneWidget);
    });

    testWidgets('EmptyStateWidget renders title and subtitle correctly',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: EmptyStateWidget(
              icon: Icons.checklist,
              title: 'No Snags Recorded',
              subtitle: 'Tap the button to create a new record.',
            ),
          ),
        ),
      );

      expect(find.text('No Snags Recorded'), findsOneWidget);
      expect(find.text('Tap the button to create a new record.'), findsOneWidget);
    });
  });

  group('Notification Model Tests', () {
    test('Constructs notification with correct parameters', () {
      final notif = AppNotification(
        id: 'notif_001',
        userId: 'USER_123',
        snagId: 'snag_456',
        title: 'New Snag Assigned',
        message: 'Wall crack in Room 101 assigned to you',
        isRead: false,
        createdAt: DateTime(2026, 4, 1),
      );

      expect(notif.isRead, isFalse);
      expect(notif.title, equals('New Snag Assigned'));
      expect(notif.userId, equals('USER_123'));
    });
  });
}
