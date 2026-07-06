import 'package:cloud_firestore/cloud_firestore.dart';

class DashboardRepository {
  final FirebaseFirestore _db;
  DashboardRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  Stream<Map<String, dynamic>> campusStatsStream() {
    return _db.collection('campusStats').doc('current').snapshots().map(
          (snap) => snap.data() ?? {},
        );
  }

  Stream<List<Map<String, dynamic>>> topRoomsStream() {
    return _db.collection('rooms').snapshots().map((snap) {
      final list = snap.docs.map((d) => {'id': d.id, ...d.data()}).toList();
      list.sort((a, b) =>
          (b['usagePercent'] ?? 0).compareTo(a['usagePercent'] ?? 0));
      return list;
    });
  }
}
