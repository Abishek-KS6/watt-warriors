import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/leaderboard_repository.dart';

final leaderboardStreamProvider =
    StreamProvider.autoDispose
        List<Map<String, dynamic>>>((ref) {
  return ref
      .watch(leaderboardRepositoryProvider)
      .departmentsStream();
});