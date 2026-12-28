import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/services/live_websocket_service.dart';

final liveWebSocketServiceProvider = Provider<LiveWebSocketService>((ref) {
  final service = LiveWebSocketService();
  ref.onDispose(() {
    service.dispose();
  });
  return service;
});

final liveEventsStreamProvider = StreamProvider.autoDispose<Object>((ref) {
  final service = ref.watch(liveWebSocketServiceProvider);
  return service.events;
});
