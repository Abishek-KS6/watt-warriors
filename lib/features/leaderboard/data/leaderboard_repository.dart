import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final leaderboardRepositoryProvider =
    Provider((ref) => LeaderboardRepository());

class LeaderboardRepository {
  final _db = FirebaseFirestore.instance;

  Stream<List<Map<String, dynamic>>>
      departmentsStream() {
    return _db
        .collection('departments')
        .snapshots(includeMetadataChanges: false)
        .map((snap) {
          final list = snap.docs
              .map((d) => {
                    'id': d.id,
                    ...d.data(),
                  })
              .toList();
          list.sort((a, b) =>
              (a['rank'] as int? ?? 99)
                  .compareTo(
                      b['rank'] as int? ?? 99));
          return list;
        });
  }
}