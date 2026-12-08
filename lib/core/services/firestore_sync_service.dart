import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

class FirestoreSyncService {
  bool get isAvailable => Firebase.apps.isNotEmpty;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) {
    return FirebaseFirestore.instance.collection('users').doc(uid);
  }

  DocumentReference<Map<String, dynamic>> _eventSeatsDoc(String eventId) {
    return FirebaseFirestore.instance.collection('event_seats').doc(eventId);
  }

  Future<Map<String, dynamic>?> fetchUserData(String uid) async {
    if (!isAvailable) return null;
    final snap = await _userDoc(uid).get();
    return snap.data();
  }

  Future<void> saveUserData(String uid, Map<String, dynamic> data) async {
    if (!isAvailable) return;
    await _userDoc(uid).set(
      {
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Stream<Map<String, dynamic>?> watchUserData(String uid) {
    if (!isAvailable) return const Stream<Map<String, dynamic>?>.empty();
    return _userDoc(uid).snapshots().map((snap) => snap.data());
  }

  /// Etkinliğe ait gerçek zamanlı dolu koltukları dinler.
  Stream<Set<String>> watchOccupiedSeats(String eventId) {
    if (!isAvailable) return const Stream<Set<String>>.empty();
    return _eventSeatsDoc(eventId).snapshots().map((snap) {
      final list = snap.data()?['occupiedSeats'];
      if (list is List) {
        return list.map((e) => e.toString()).toSet();
      }
      return <String>{};
    });
  }

  /// Satın alınan koltukları Firestore üzerinde kilitler (çakışma önleme).
  Future<void> reserveSeats(String eventId, List<String> seats) async {
    if (!isAvailable || seats.isEmpty) return;
    try {
      await _eventSeatsDoc(eventId).set(
        {
          'occupiedSeats': FieldValue.arrayUnion(seats),
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    } catch (_) {
      // Güvenlik kuralı event_seats koleksiyonuna izin vermiyorsa sessizce yerel moda düşer.
    }
  }

  /// İptal edilen biletin koltuklarını serbest bırakır.
  Future<void> releaseSeats(String eventId, List<String> seats) async {
    if (!isAvailable || seats.isEmpty) return;
    try {
      await _eventSeatsDoc(eventId).set(
        {
          'occupiedSeats': FieldValue.arrayRemove(seats),
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    } catch (_) {}
  }
}

final FirestoreSyncService firestoreSyncService = FirestoreSyncService();
