import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

class FirestoreSyncService {
  bool get isAvailable => Firebase.apps.isNotEmpty;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) {
    return FirebaseFirestore.instance.collection('users').doc(uid);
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
}

final FirestoreSyncService firestoreSyncService = FirestoreSyncService();
