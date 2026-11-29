import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/bus_stop.dart';
import '../models/journey.dart';

/// Firestore layout
///
/// users/{uid}                       name, phone, language, emergencyContacts[]
/// users/{uid}/journeys/{id}         destination, lat, lng, startedAt, endedAt, status
/// users/{uid}/callRequests/{id}     type, phone, language, destination  -> Cloud Function
class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String get _uid => FirebaseAuth.instance.currentUser!.uid;
  DocumentReference<Map<String, dynamic>> get _userRef =>
      _db.collection('users').doc(_uid);

  Future<void> createUserProfile(String uid,
      {required String name, required String phone}) {
    return _db.collection('users').doc(uid).set({
      'name': name,
      'phone': phone,
      'language': 'en',
      'emergencyContacts': [],
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Stream<Map<String, dynamic>> profileStream() =>
      _userRef.snapshots().map((s) => s.data() ?? {});

  Future<Map<String, dynamic>> getProfile() async =>
      (await _userRef.get()).data() ?? {};

  Future<void> updateProfile(Map<String, dynamic> data) =>
      _userRef.set(data, SetOptions(merge: true));

  Future<void> saveContacts(List<EmergencyContact> list) =>
      _userRef.set({'emergencyContacts': list.map((e) => e.toMap()).toList()},
          SetOptions(merge: true));

  // ---------- Journeys ----------
  Future<String> startJourney(BusStop stop) async {
    final ref = await _userRef.collection('journeys').add({
      'destination': stop.name,
      'lat': stop.lat,
      'lng': stop.lng,
      'startedAt': FieldValue.serverTimestamp(),
      'status': 'active',
    });
    return ref.id;
  }

  Future<void> endJourney(String id, String status) =>
      _userRef.collection('journeys').doc(id).update({
        'status': status,
        'endedAt': FieldValue.serverTimestamp(),
      });

  Stream<List<JourneyRecord>> journeyHistory() => _userRef
      .collection('journeys')
      .orderBy('startedAt', descending: true)
      .limit(50)
      .snapshots()
      .map((s) => s.docs.map(JourneyRecord.fromDoc).toList());

  // ---------- Calls (handled by Cloud Function + Twilio) ----------
  /// type: 'passenger' | 'emergency'
  Future<void> requestCall({
    required String type,
    required String phone,
    required String language,
    required String destination,
    String? passengerName,
    double? lat,
    double? lng,
  }) {
    return _userRef.collection('callRequests').add({
      'type': type,
      'phone': phone,
      'language': language,
      'destination': destination,
      'passengerName': passengerName,
      'lat': lat,
      'lng': lng,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
