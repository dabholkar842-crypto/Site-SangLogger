import 'package:cloud_firestore/cloud_firestore.dart';

class AppRole {
  static const String engineer = 'engineer';
  static const String worker = 'worker';

  static String getLabel(String role) {
    switch (role.toLowerCase()) {
      case engineer:
        return 'Engineer';
      case worker:
        return 'Worker';
      default:
        return 'User';
    }
  }
}

class AppUser {
  final String uid;
  final String email;
  final String role; // 'engineer' or 'worker'
  final DateTime createdAt;
  final bool isActive;

  AppUser({
    required this.uid,
    required this.email,
    required this.role,
    required this.createdAt,
    this.isActive = true,
  });

  bool get isEngineer => role == AppRole.engineer;
  bool get isWorker => role == AppRole.worker;

  /// Role label with short UID for display without inventing personal names
  String get roleDisplayLabel {
    final shortUid = uid.length >= 6 ? uid.substring(0, 6).toUpperCase() : uid;
    return '${AppRole.getLabel(role)} #$shortUid';
  }

  factory AppUser.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
    return AppUser(
      uid: doc.id,
      email: data['email'] as String? ?? '',
      role: data['role'] as String? ?? AppRole.worker,
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      isActive: data['isActive'] as bool? ?? true,
    );
  }

  factory AppUser.fromMap(Map<String, dynamic> data, String id) {
    return AppUser(
      uid: id,
      email: data['email'] as String? ?? '',
      role: data['role'] as String? ?? AppRole.worker,
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] is Timestamp
              ? (data['createdAt'] as Timestamp).toDate()
              : DateTime.tryParse(data['createdAt'].toString()) ?? DateTime.now())
          : DateTime.now(),
      isActive: data['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'role': role,
      'createdAt': Timestamp.fromDate(createdAt),
      'isActive': isActive,
    };
  }
}
