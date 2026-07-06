import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final roomRepositoryProvider =
    Provider((ref) => RoomRepository());

class RoomRepository {
  final _db = FirebaseFirestore.instance;

  Stream<Map<String, dynamic>> roomStream(
      String roomId) {
    return _db
        .collection('rooms')
        .doc(roomId)
        .snapshots()
        .map((doc) =>
            doc.exists
                ? {'id': doc.id, ...doc.data()!}
                : {});
  }
}