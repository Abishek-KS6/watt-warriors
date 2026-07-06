import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final alertsRepositoryProvider =
    Provider((ref) => AlertsRepository());

class AlertsRepository {
  final _db = FirebaseFirestore.instance;

  Stream<List<Map<String, dynamic>>> alertsStream() {
    return _db
        .collection('alerts')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => {'id': d.id, ...d.data()})
            .toList());
  }
}