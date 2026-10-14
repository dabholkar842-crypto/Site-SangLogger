import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/snag_model.dart';
import '../models/notification_model.dart';

class FirestoreService {
  static final FirestoreService instance = FirestoreService._internal();
  FirestoreService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _usersRef => _firestore.collection('users');
  CollectionReference get _snagsRef => _firestore.collection('snags');
  CollectionReference get _notificationsRef => _firestore.collection('notifications');

  // ===========================================================================
  // USERS OPERATIONS
  // ===========================================================================

  Stream<AppUser?> streamUserProfile(String uid) {
    return _usersRef.doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return AppUser.fromFirestore(doc);
    });
  }

  Future<AppUser?> getUserProfile(String uid) async {
    final doc = await _usersRef.doc(uid).get();
    if (!doc.exists) return null;
    return AppUser.fromFirestore(doc);
  }

  /// Stream of active workers available for snag assignment
  Stream<List<AppUser>> streamEligibleWorkers() {
    return _usersRef
        .where('role', isEqualTo: AppRole.worker)
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => AppUser.fromFirestore(doc)).toList());
  }

  Future<List<AppUser>> getEligibleWorkers() async {
    final snapshot = await _usersRef
        .where('role', isEqualTo: AppRole.worker)
        .where('isActive', isEqualTo: true)
        .get();
    return snapshot.docs.map((doc) => AppUser.fromFirestore(doc)).toList();
  }

  // ===========================================================================
  // SNAGS OPERATIONS
  // ===========================================================================

  /// Create a new snag document
  Future<String> createSnag({
    required String title,
    required String description,
    required String beforePhotoUrl,
    required String floor,
    required String room,
    required String location,
    required String priority,
    required String reportedBy,
    required String assignedTo,
  }) async {
    final docRef = _snagsRef.doc();
    final now = FieldValue.serverTimestamp();

    final data = {
      'title': title.trim(),
      'description': description.trim(),
      'beforePhotoUrl': beforePhotoUrl,
      'afterPhotoUrl': null,
      'floor': floor.trim(),
      'room': room.trim(),
      'location': location.trim(),
      'priority': priority,
      'status': SnagStatus.open,
      'reportedBy': reportedBy,
      'assignedTo': assignedTo,
      'createdAt': now,
      'updatedAt': now,
      'startedAt': null,
      'completedAt': null,
      'closedAt': null,
      'closingRemark': '',
      'reworkReason': '',
    };

    await docRef.set(data);

    // Notify assigned worker if assigned
    if (assignedTo.isNotEmpty) {
      await createNotification(
        userId: assignedTo,
        snagId: docRef.id,
        title: 'New Snag Assigned',
        message: 'You have been assigned to snag: $title ($floor, $room)',
      );
    }

    return docRef.id;
  }

  /// Stream single snag
  Stream<Snag?> streamSnag(String id) {
    return _snagsRef.doc(id).snapshots().map((doc) {
      if (!doc.exists) return null;
      return Snag.fromFirestore(doc);
    });
  }

  /// Stream all snags for Engineer (real-time stream)
  Stream<List<Snag>> streamAllSnags() {
    return _snagsRef
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Snag.fromFirestore(doc)).toList());
  }

  /// Stream snags assigned to a specific Worker
  Stream<List<Snag>> streamWorkerSnags(String workerUid) {
    return _snagsRef
        .where('assignedTo', isEqualTo: workerUid)
        .snapshots()
        .map((snapshot) {
          final list = snapshot.docs.map((doc) => Snag.fromFirestore(doc)).toList();
          list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return list;
        });
  }

  /// Assign or reassign worker to a snag (Engineer action)
  Future<void> assignWorker({
    required String snagId,
    required String workerUid,
    required String engineerUid,
    required String snagTitle,
  }) async {
    await _snagsRef.doc(snagId).update({
      'assignedTo': workerUid,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    if (workerUid.isNotEmpty) {
      await createNotification(
        userId: workerUid,
        snagId: snagId,
        title: 'Task Assigned',
        message: 'You have been assigned to snag "$snagTitle".',
      );
    }
  }

  /// Worker starts task: Open -> In Progress
  Future<void> startTask({
    required String snagId,
    required String workerUid,
    required String reportingEngineerUid,
    required String snagTitle,
  }) async {
    final doc = await _snagsRef.doc(snagId).get();
    if (!doc.exists) throw 'Snag record not found.';
    final data = doc.data() as Map<String, dynamic>;
    if (data['assignedTo'] != workerUid) {
      throw 'Permission denied: Task is not assigned to you.';
    }
    if (data['status'] != SnagStatus.open && data['status'] != SnagStatus.inProgress) {
      throw 'Cannot start task from status "${data['status']}".';
    }

    await _snagsRef.doc(snagId).update({
      'status': SnagStatus.inProgress,
      'startedAt': data['startedAt'] ?? FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    if (reportingEngineerUid.isNotEmpty) {
      await createNotification(
        userId: reportingEngineerUid,
        snagId: snagId,
        title: 'Work Started',
        message: 'Worker has started work on snag "$snagTitle".',
      );
    }
  }

  /// Worker submits completed work: In Progress -> Completed
  Future<void> submitWorkForVerification({
    required String snagId,
    required String workerUid,
    required String afterPhotoUrl,
    required String completionRemark,
    required String reportingEngineerUid,
    required String snagTitle,
  }) async {
    if (afterPhotoUrl.isEmpty) {
      throw 'An after-photograph is required before submitting work for verification.';
    }
    if (completionRemark.trim().isEmpty) {
      throw 'A completion remark is required before submitting work.';
    }

    final doc = await _snagsRef.doc(snagId).get();
    if (!doc.exists) throw 'Snag record not found.';
    final data = doc.data() as Map<String, dynamic>;
    if (data['assignedTo'] != workerUid) {
      throw 'Permission denied: Task is not assigned to you.';
    }

    await _snagsRef.doc(snagId).update({
      'status': SnagStatus.completed,
      'afterPhotoUrl': afterPhotoUrl,
      'closingRemark': completionRemark.trim(),
      'completedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    if (reportingEngineerUid.isNotEmpty) {
      await createNotification(
        userId: reportingEngineerUid,
        snagId: snagId,
        title: 'Work Ready for Verification',
        message: 'Snag "$snagTitle" has been submitted for your inspection.',
      );
    }
  }

  /// Engineer rejects work: Completed -> In Progress (with rework reason)
  Future<void> rejectWork({
    required String snagId,
    required String engineerUid,
    required String reworkReason,
    required String workerUid,
    required String snagTitle,
  }) async {
    if (reworkReason.trim().isEmpty) {
      throw 'A detailed rework reason is required to return a task for corrections.';
    }

    await _snagsRef.doc(snagId).update({
      'status': SnagStatus.inProgress,
      'reworkReason': reworkReason.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    if (workerUid.isNotEmpty) {
      await createNotification(
        userId: workerUid,
        snagId: snagId,
        title: 'Corrections Requested',
        message: 'Snag "$snagTitle" returned for rework: ${reworkReason.trim()}',
      );
    }
  }

  /// Engineer approves and closes snag: Completed -> Closed
  Future<void> approveAndCloseSnag({
    required String snagId,
    required String engineerUid,
    required String closingRemark,
    required String workerUid,
    required String snagTitle,
  }) async {
    await _snagsRef.doc(snagId).update({
      'status': SnagStatus.closed,
      'closingRemark': closingRemark.trim().isNotEmpty ? closingRemark.trim() : 'Work inspected and approved.',
      'closedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    if (workerUid.isNotEmpty) {
      await createNotification(
        userId: workerUid,
        snagId: snagId,
        title: 'Snag Approved & Closed',
        message: 'Your work on "$snagTitle" has been inspected and approved.',
      );
    }
  }

  // ===========================================================================
  // NOTIFICATIONS OPERATIONS
  // ===========================================================================

  Stream<List<AppNotification>> streamUserNotifications(String userId) {
    return _notificationsRef
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
          final list = snapshot.docs
              .map((doc) => AppNotification.fromFirestore(doc))
              .toList();
          list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return list;
        });
  }

  Future<void> createNotification({
    required String userId,
    required String snagId,
    required String title,
    required String message,
  }) async {
    await _notificationsRef.add({
      'userId': userId,
      'snagId': snagId,
      'title': title,
      'message': message,
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> markNotificationAsRead(String notificationId) async {
    await _notificationsRef.doc(notificationId).update({'isRead': true});
  }
}
