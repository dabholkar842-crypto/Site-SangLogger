import 'package:cloud_firestore/cloud_firestore.dart';

class SnagStatus {
  static const String open = 'Open';
  static const String inProgress = 'In Progress';
  static const String completed = 'Completed';
  static const String closed = 'Closed';

  static const List<String> all = [open, inProgress, completed, closed];
}

class SnagPriority {
  static const String high = 'High';
  static const String medium = 'Medium';
  static const String low = 'Low';

  static const List<String> all = [high, medium, low];
}

class Snag {
  final String id;
  final String title;
  final String description;
  final String beforePhotoUrl;
  final String? afterPhotoUrl;
  final String floor;
  final String room;
  final String location;
  final String priority;
  final String status;
  final String reportedBy; // Engineer UID
  final String assignedTo; // Worker UID
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final DateTime? closedAt;
  final String closingRemark;
  final String reworkReason;

  Snag({
    required this.id,
    required this.title,
    required this.description,
    required this.beforePhotoUrl,
    this.afterPhotoUrl,
    required this.floor,
    required this.room,
    required this.location,
    required this.priority,
    required this.status,
    required this.reportedBy,
    required this.assignedTo,
    required this.createdAt,
    required this.updatedAt,
    this.startedAt,
    this.completedAt,
    this.closedAt,
    this.closingRemark = '',
    this.reworkReason = '',
  });

  bool get isOpen => status == SnagStatus.open;
  bool get isInProgress => status == SnagStatus.inProgress;
  bool get isCompleted => status == SnagStatus.completed;
  bool get isClosed => status == SnagStatus.closed;

  /// Short snag ID for display
  String get shortId {
    if (id.length <= 8) return id.toUpperCase();
    return id.substring(0, 8).toUpperCase();
  }

  /// Assigned worker display label without inventing names
  String get assignedWorkerLabel {
    if (assignedTo.isEmpty) return 'Unassigned';
    final short = assignedTo.length > 6 ? assignedTo.substring(0, 6).toUpperCase() : assignedTo.toUpperCase();
    return 'Worker #$short';
  }

  /// Engineer display label without inventing names
  String get reportingEngineerLabel {
    if (reportedBy.isEmpty) return 'Unknown Engineer';
    final short = reportedBy.length > 6 ? reportedBy.substring(0, 6).toUpperCase() : reportedBy.toUpperCase();
    return 'Engineer #$short';
  }

  factory Snag.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
    return Snag.fromMap(data, doc.id);
  }

  factory Snag.fromMap(Map<String, dynamic> data, String id) {
    DateTime parseDate(dynamic value, DateTime fallback) {
      if (value is Timestamp) return value.toDate();
      if (value is String) return DateTime.tryParse(value) ?? fallback;
      return fallback;
    }

    DateTime? parseNullableDate(dynamic value) {
      if (value == null) return null;
      if (value is Timestamp) return value.toDate();
      if (value is String) return DateTime.tryParse(value);
      return null;
    }

    final now = DateTime.now();
    return Snag(
      id: id,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      beforePhotoUrl: data['beforePhotoUrl'] as String? ?? '',
      afterPhotoUrl: data['afterPhotoUrl'] as String?,
      floor: data['floor'] as String? ?? '',
      room: data['room'] as String? ?? '',
      location: data['location'] as String? ?? '',
      priority: data['priority'] as String? ?? SnagPriority.medium,
      status: data['status'] as String? ?? SnagStatus.open,
      reportedBy: data['reportedBy'] as String? ?? '',
      assignedTo: data['assignedTo'] as String? ?? '',
      createdAt: parseDate(data['createdAt'], now),
      updatedAt: parseDate(data['updatedAt'], now),
      startedAt: parseNullableDate(data['startedAt']),
      completedAt: parseNullableDate(data['completedAt']),
      closedAt: parseNullableDate(data['closedAt']),
      closingRemark: data['closingRemark'] as String? ?? '',
      reworkReason: data['reworkReason'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'beforePhotoUrl': beforePhotoUrl,
      'afterPhotoUrl': afterPhotoUrl,
      'floor': floor,
      'room': room,
      'location': location,
      'priority': priority,
      'status': status,
      'reportedBy': reportedBy,
      'assignedTo': assignedTo,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'startedAt': startedAt != null ? Timestamp.fromDate(startedAt!) : null,
      'completedAt': completedAt != null ? Timestamp.fromDate(completedAt!) : null,
      'closedAt': closedAt != null ? Timestamp.fromDate(closedAt!) : null,
      'closingRemark': closingRemark,
      'reworkReason': reworkReason,
    };
  }

  Snag copyWith({
    String? id,
    String? title,
    String? description,
    String? beforePhotoUrl,
    String? afterPhotoUrl,
    String? floor,
    String? room,
    String? location,
    String? priority,
    String? status,
    String? reportedBy,
    String? assignedTo,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? startedAt,
    DateTime? completedAt,
    DateTime? closedAt,
    String? closingRemark,
    String? reworkReason,
  }) {
    return Snag(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      beforePhotoUrl: beforePhotoUrl ?? this.beforePhotoUrl,
      afterPhotoUrl: afterPhotoUrl ?? this.afterPhotoUrl,
      floor: floor ?? this.floor,
      room: room ?? this.room,
      location: location ?? this.location,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      reportedBy: reportedBy ?? this.reportedBy,
      assignedTo: assignedTo ?? this.assignedTo,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      closedAt: closedAt ?? this.closedAt,
      closingRemark: closingRemark ?? this.closingRemark,
      reworkReason: reworkReason ?? this.reworkReason,
    );
  }
}
