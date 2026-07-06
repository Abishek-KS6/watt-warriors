import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/alerts_repository.dart';

final alertsStreamProvider =
    StreamProvider.autoDispose<List<Map<String, dynamic>>>((ref) {
  return ref
      .watch(alertsRepositoryProvider)
      .alertsStream();
});