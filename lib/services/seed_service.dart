import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/snag_model.dart';

class SeedService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static const List<Map<String, String>> sampleDefects = [
    {
      'title': 'Structural hairline crack in plaster',
      'description': 'Diagonal hairline crack extending from corner of doorway across lintel.',
      'floor': 'Ground Floor',
      'room': 'Entrance Lobby',
      'location': 'North entrance column',
      'priority': 'High',
    },
    {
      'title': 'Moisture seepage around bathroom pipe sleeve',
      'description': 'Damp patch and efflorescence visible around vertical plumbing penetration.',
      'floor': '1st Floor',
      'room': 'Restroom 102',
      'location': 'Shaft duct wall',
      'priority': 'High',
    },
    {
      'title': 'Hollow sounding vitrified floor tile',
      'description': 'Insufficient mortar bed beneath tile resulting in debonding sound under foot.',
      'floor': '2nd Floor',
      'room': 'Conference Room',
      'location': 'Center aisle grid C4',
      'priority': 'Medium',
    },
    {
      'title': 'Exposed conduit wiring without junction box cover',
      'description': 'Electrical conduit terminal left unblanked near false ceiling suspension.',
      'floor': '3rd Floor',
      'room': 'Electrical Room',
      'location': 'Sub-panel distribution board',
      'priority': 'High',
    },
    {
      'title': 'Uneven paint coat and roller lap marks',
      'description': 'Secondary coat shows visible roller overlapping and flashing in daylight.',
      'floor': '1st Floor',
      'room': 'Office 104',
      'location': 'East partition wall',
      'priority': 'Low',
    },
    {
      'title': 'Misaligned door frame and latch plate strike',
      'description': 'Timber door frame out of plumb by 4mm; latch does not catch without force.',
      'floor': '2nd Floor',
      'room': 'Office 205',
      'location': 'Corridor entrance door',
      'priority': 'Medium',
    },
    {
      'title': 'Window perimeter silicone sealant gap',
      'description': 'Weather silicone bead incomplete at bottom exterior sill junction.',
      'floor': '4th Floor',
      'room': 'Corner Office 401',
      'location': 'North façade glazing',
      'priority': 'Medium',
    },
    {
      'title': 'Damaged gypsum board ceiling panel',
      'description': 'Corner dent and paper tear caused during AC duct installation.',
      'floor': '3rd Floor',
      'room': 'Meeting Room B',
      'location': 'Drop ceiling perimeter',
      'priority': 'Low',
    },
    {
      'title': 'Chipped skirting tile edge',
      'description': 'Skirting tile corner fractured during equipment movement.',
      'floor': 'Ground Floor',
      'room': 'Reception Area',
      'location': 'West wall base',
      'priority': 'Low',
    },
    {
      'title': 'Unanchored plumbing waste trap bracket',
      'description': 'PVC waste pipe support clip detached from soffit concrete slab.',
      'floor': 'Basement 1',
      'room': 'Pump Room',
      'location': 'Overhead drainage line',
      'priority': 'High',
    },
  ];

  /// Seed exactly 50 realistic snags directly into Firestore
  static Future<int> seed50Snags({
    required String engineerUid,
    required String workerUid,
  }) async {
    final batch = _firestore.batch();
    final collection = _firestore.collection('snags');

    final statuses = [
      SnagStatus.open,
      SnagStatus.inProgress,
      SnagStatus.completed,
      SnagStatus.closed,
    ];

    const placeholderPhoto = 'https://images.unsplash.com/photo-1541888946425-d0fbb1861571?w=600';
    const afterPhoto = 'https://images.unsplash.com/photo-1504307651254-35680f356dfd?w=600';

    int count = 0;
    final now = DateTime.now();

    for (int i = 1; i <= 50; i++) {
      final sample = sampleDefects[(i - 1) % sampleDefects.length];
      final status = statuses[(i - 1) % statuses.length];
      final floorNum = (i % 5) + 1;
      final roomNum = 100 * floorNum + (i % 20);

      final docRef = collection.doc();
      final createdAt = now.subtract(Duration(days: 50 - i, hours: (i * 3) % 24));
      final updatedAt = createdAt.add(const Duration(hours: 6));
      final startedAt = status != SnagStatus.open ? createdAt.add(const Duration(hours: 4)) : null;
      final completedAt = (status == SnagStatus.completed || status == SnagStatus.closed)
          ? createdAt.add(const Duration(hours: 12))
          : null;
      final closedAt = status == SnagStatus.closed
          ? createdAt.add(const Duration(hours: 24))
          : null;

      final data = {
        'title': '${sample['title']} (#$i)',
        'description': sample['description'],
        'beforePhotoUrl': placeholderPhoto,
        'afterPhotoUrl': (status == SnagStatus.completed || status == SnagStatus.closed) ? afterPhoto : null,
        'floor': 'Floor $floorNum',
        'room': 'Room $roomNum',
        'location': sample['location'],
        'priority': sample['priority'],
        'status': status,
        'reportedBy': engineerUid,
        'assignedTo': workerUid,
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
        'startedAt': startedAt != null ? Timestamp.fromDate(startedAt) : null,
        'completedAt': completedAt != null ? Timestamp.fromDate(completedAt) : null,
        'closedAt': closedAt != null ? Timestamp.fromDate(closedAt) : null,
        'closingRemark': status == SnagStatus.closed ? 'Verified and closed on site inspection.' : (status == SnagStatus.completed ? 'Rectified as per site specifications.' : ''),
        'reworkReason': '',
      };

      batch.set(docRef, data);
      count++;
    }

    await batch.commit();
    return count;
  }
}
