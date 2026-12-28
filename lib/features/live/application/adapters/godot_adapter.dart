import '../../domain/models/live_protocol.dart';

class GodotRpcPacket {
  final String method;
  final String nodePath;
  final List<dynamic> args;

  const GodotRpcPacket({
    required this.method,
    required this.nodePath,
    required this.args,
  });

  Map<String, dynamic> toJson() => {
    'method': method,
    'node_path': nodePath,
    'args': args,
  };

  factory GodotRpcPacket.fromJson(Map<String, dynamic> json) {
    return GodotRpcPacket(
      method: json['method'] as String? ?? '',
      nodePath: json['node_path'] as String? ?? '',
      args: json['args'] as List<dynamic>? ?? [],
    );
  }
}

class GodotAdapter {
  /// Translates a shared [LiveCommand] into a Godot RPC packet for 3D node manipulation
  static GodotRpcPacket commandToGodotRpc(LiveCommand command) {
    final nodePath =
        '/root/MainWorld/Objects/${command.objectId ?? "DefaultNode"}';

    switch (command.type) {
      case 'world.object.move':
        final pos = command.payload['position'] as Map<String, dynamic>? ?? {};
        final v = Vector3D.fromJson(pos);
        return GodotRpcPacket(
          method: 'rpc_set_position',
          nodePath: nodePath,
          args: [v.x, v.y, v.z],
        );
      case 'world.object.set_state':
        return GodotRpcPacket(
          method: 'rpc_set_state',
          nodePath: nodePath,
          args: [command.payload['action'] ?? 'toggle'],
        );
      default:
        return GodotRpcPacket(
          method: 'rpc_generic_command',
          nodePath: nodePath,
          args: [command.type, command.payload],
        );
    }
  }

  /// Translates a Godot incoming RPC packet back into a standardized [LiveEvent]
  static LiveEvent godotRpcToLiveEvent(
    GodotRpcPacket packet,
    String spaceId,
    String actorId,
  ) {
    return LiveEvent(
      event: 'godot.node.updated',
      eventId: 'evt_godot_${DateTime.now().millisecondsSinceEpoch}',
      spaceId: spaceId,
      actorId: actorId,
      occurredAt: DateTime.now(),
      payload: {
        'method': packet.method,
        'node_path': packet.nodePath,
        'args': packet.args,
      },
    );
  }
}
