import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/scan_result.dart';

class HistoryStats {
  const HistoryStats({required this.total, required this.scams});

  final int total;
  final int scams;
}

abstract class HistoryService {
  Stream<List<ScanResult>> watch(String uid, {int limit = 100});
  Future<HistoryStats> stats(String uid);
  Future<void> delete(String uid, String scanId);
  Future<void> deleteAll(String uid);

  /// Everything, in a form that can be written to a file.
  Future<List<Map<String, dynamic>>> export(String uid);
}

class FirestoreHistoryService implements HistoryService {
  CollectionReference<Map<String, dynamic>> _scans(String uid) =>
      FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('scans');

  @override
  Stream<List<ScanResult>> watch(String uid, {int limit = 100}) =>
      _scans(uid)
          .orderBy('created_at', descending: true)
          .limit(limit)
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
  Future<HistoryStats> stats(String uid) async {
    final counts = await Future.wait([
      _scans(uid).count().get(),
      _scans(uid).where('verdict', isEqualTo: 'scam').count().get(),
    ]);
    return HistoryStats(
      total: counts[0].count ?? 0,
      scams: counts[1].count ?? 0,
    );
  }

  @override
  Future<void> delete(String uid, String scanId) =>
      _scans(uid).doc(scanId).delete();

  @override
  Future<void> deleteAll(String uid) async {
    while (true) {
      // From the server, so checks missing on this phone are deleted too.
      final page = await _scans(uid)
          .limit(300)
          .get(const GetOptions(source: Source.server));
      if (page.docs.isEmpty) return;
      final batch = FirebaseFirestore.instance.batch();
      for (final doc in page.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }
  }

  @override
  Future<List<Map<String, dynamic>>> export(String uid) async {
    final all = await _scans(uid).orderBy('created_at').get();
    return [
      for (final doc in all.docs)
        {
          ...doc.data(),
          'created_at': (doc.data()['created_at'] as Timestamp?)
              ?.toDate()
              .toUtc()
              .toIso8601String(),
        },
    ];
  }
}
