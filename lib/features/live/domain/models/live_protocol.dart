class Vector3D {
  final double x;
  final double y;
  final double z;

  const Vector3D({this.x = 0.0, this.y = 0.0, this.z = 0.0});

  factory Vector3D.fromJson(Map<String, dynamic> json) {
    return Vector3D(
      x: (json['x'] as num?)?.toDouble() ?? 0.0,
      y: (json['y'] as num?)?.toDouble() ?? 0.0,
      z: (json['z'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() => {'x': x, 'y': y, 'z': z};

  Vector3D copyWith({double? x, double? y, double? z}) {
    return Vector3D(x: x ?? this.x, y: y ?? this.y, z: z ?? this.z);
  }
}

class LiveCommand {
  final String type;
  final int protocolVersion;
  final String requestId;
  final String spaceId;
  final String? objectId;
  final Map<String, dynamic> payload;

  const LiveCommand({
    required this.type,
    this.protocolVersion = 1,
    required this.requestId,
    required this.spaceId,
    this.objectId,
    this.payload = const {},
  });

  factory LiveCommand.fromJson(Map<String, dynamic> json) {
    return LiveCommand(
      type: json['type'] as String? ?? '',
      protocolVersion: json['protocol_version'] as int? ?? 1,
      requestId: json['request_id'] as String? ?? '',
      spaceId: json['space_id'] as String? ?? '',
      objectId: json['object_id'] as String?,
      payload: json['payload'] as Map<String, dynamic>? ?? {},
    );
  }

  Map<String, dynamic> toJson() => {
    'type': type,
    'protocol_version': protocolVersion,
    'request_id': requestId,
    'space_id': spaceId,
    if (objectId != null) 'object_id': objectId,
    'payload': payload,
  };
}

class LiveEvent {
  final String event;
  final int protocolVersion;
  final String eventId;
  final String spaceId;
  final String? objectId;
  final int version;
  final String actorId;
  final DateTime occurredAt;
  final Map<String, dynamic> payload;

  const LiveEvent({
    required this.event,
    this.protocolVersion = 1,
    required this.eventId,
    required this.spaceId,
    this.objectId,
    this.version = 1,
    required this.actorId,
    required this.occurredAt,
    this.payload = const {},
  });

  factory LiveEvent.fromJson(Map<String, dynamic> json) {
    return LiveEvent(
      event: json['event'] as String? ?? '',
      protocolVersion: json['protocol_version'] as int? ?? 1,
      eventId: json['event_id'] as String? ?? '',
      spaceId: json['space_id'] as String? ?? '',
      objectId: json['object_id'] as String?,
      version: json['version'] as int? ?? 1,
      actorId: json['actor_id'] as String? ?? '',
      occurredAt: json['occurred_at'] != null
          ? DateTime.parse(json['occurred_at'] as String)
          : DateTime.now(),
      payload: json['payload'] as Map<String, dynamic>? ?? {},
    );
  }

  Map<String, dynamic> toJson() => {
    'event': event,
    'protocol_version': protocolVersion,
    'event_id': eventId,
    'space_id': spaceId,
    if (objectId != null) 'object_id': objectId,
    'version': version,
    'actor_id': actorId,
    'occurred_at': occurredAt.toIso8601String(),
    'payload': payload,
  };
}
