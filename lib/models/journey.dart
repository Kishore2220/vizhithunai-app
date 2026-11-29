import 'package:cloud_firestore/cloud_firestore.dart';

class JourneyRecord {
  final String id;
  final String destination;
  final double lat;
  final double lng;
  final DateTime startedAt;
  final DateTime? endedAt;
  final String status; // active | arrived | missed | cancelled

  JourneyRecord({
    required this.id,
    required this.destination,
    required this.lat,
    required this.lng,
    required this.startedAt,
    this.endedAt,
    required this.status,
  });

  factory JourneyRecord.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data()!;
    return JourneyRecord(
      id: d.id,
      destination: m['destination'] ?? '',
      lat: (m['lat'] as num).toDouble(),
      lng: (m['lng'] as num).toDouble(),
      startedAt: (m['startedAt'] as Timestamp).toDate(),
      endedAt: (m['endedAt'] as Timestamp?)?.toDate(),
      status: m['status'] ?? 'active',
    );
  }
}

class EmergencyContact {
  final String name;
  final String phone;
  EmergencyContact(this.name, this.phone);

  Map<String, dynamic> toMap() => {'name': name, 'phone': phone};
  factory EmergencyContact.fromMap(Map<String, dynamic> m) =>
      EmergencyContact(m['name'] ?? '', m['phone'] ?? '');
}
