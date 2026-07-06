import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/dashboard_repository.dart';

final dashboardRepositoryProvider = Provider((_) => DashboardRepository());

final campusStatsProvider =
    StreamProvider<Map<String, dynamic>>((ref) {
  return ref.watch(dashboardRepositoryProvider).campusStatsStream();
});

final topRoomsProvider =
    StreamProvider<List<Map<String, dynamic>>>((ref) {
  return ref.watch(dashboardRepositoryProvider).topRoomsStream();
});
