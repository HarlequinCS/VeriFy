import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/scan_result.dart';

abstract class HistoryService {
  Stream<List<ScanResult>> watch(String uid);
  Future<void> delete(String uid, String scanId);
}

class FirestoreHistoryService implements HistoryService {
  CollectionReference<Map<String, dynamic>> _scans(String uid) =>
      FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('scans');

  @override
  Stream<List<ScanResult>> watch(String uid) =>
      _scans(uid)
          .orderBy('created_at', descending: true)
          .limit(100)
          .snapshots()
          .map(
            (snapshot) => [
              for (final doc in snapshot.docs)
                ScanResult.fromMap(
                  doc.data(),
                  id: doc.id,
                  createdAt: (doc.data()['created_at'] as Timestamp?)?.toDate(),
                ),
            ],
          );

  @override
  Future<void> delete(String uid, String scanId) =>
      _scans(uid).doc(scanId).delete();
}
