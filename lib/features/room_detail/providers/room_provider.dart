import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/room_repository.dart';

final roomStreamProvider = StreamProvider.family<Map<String, dynamic>, String>((ref, roomId) {
  return ref
      .watch(roomRepositoryProvider)
      .roomStream(roomId);
});