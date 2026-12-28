import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../../domain/models/live_protocol.dart';

class LiveWebSocketService {
  WebSocketChannel? _channel;
  final StreamController<LiveEvent> _eventController =
      StreamController<LiveEvent>.broadcast();

  Stream<LiveEvent> get events => _eventController.stream;
  bool get isConnected => _channel != null;

  Future<void> connect(
    String wsUrl, {
    String? authToken,
    required String spaceId,
  }) async {
    try {
      final uri = Uri.parse(wsUrl).replace(
        queryParameters: {
          'space_id': spaceId,
          if (authToken != null) 'auth_token': authToken,
        },
      );

      _channel = WebSocketChannel.connect(uri);
      await _channel!.ready;

      _channel!.stream.listen(
        (data) {
          try {
            final Map<String, dynamic> jsonMap = jsonDecode(data as String);
            final event = LiveEvent.fromJson(jsonMap);
            _eventController.add(event);
          } catch (e) {
            debugPrint(
              '[LiveWebSocketService] Failed to parse incoming message: $e',
            );
          }
        },
        onError: (error) {
          debugPrint('[LiveWebSocketService] WebSocket error: $error');
        },
        onDone: () {
          debugPrint('[LiveWebSocketService] WebSocket connection closed.');
          _channel = null;
        },
      );
      debugPrint('[LiveWebSocketService] Connected to $uri');
    } catch (e) {
      debugPrint('[LiveWebSocketService] Connection failed: $e');
      _channel = null;
      rethrow;
    }
  }

  void sendCommand(LiveCommand command) {
    if (_channel == null) {
      debugPrint('[LiveWebSocketService] Cannot send command: Not connected.');
      return;
    }
    try {
      final jsonStr = jsonEncode(command.toJson());
      _channel!.sink.add(jsonStr);
    } catch (e) {
      debugPrint('[LiveWebSocketService] Failed to send command: $e');
    }
  }

  Future<void> disconnect() async {
    await _channel?.sink.close();
    _channel = null;
    debugPrint('[LiveWebSocketService] Disconnected.');
  }

  void dispose() {
    disconnect();
    _eventController.close();
  }
}
