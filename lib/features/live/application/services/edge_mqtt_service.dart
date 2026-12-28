import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

class SensorTelemetry {
  final String sensorId;
  final String metric;
  final double value;
  final String unit;
  final DateTime timestamp;

  const SensorTelemetry({
    required this.sensorId,
    required this.metric,
    required this.value,
    required this.unit,
    required this.timestamp,
  });

  factory SensorTelemetry.fromJson(Map<String, dynamic> json) {
    return SensorTelemetry(
      sensorId: json['sensor_id'] as String? ?? 'unknown',
      metric: json['metric'] as String? ?? 'temperature',
      value: (json['value'] as num?)?.toDouble() ?? 0.0,
      unit: json['unit'] as String? ?? '°C',
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'sensor_id': sensorId,
    'metric': metric,
    'value': value,
    'unit': unit,
    'timestamp': timestamp.toIso8601String(),
  };
}

class EdgeMqttService {
  final StreamController<SensorTelemetry> _telemetryController =
      StreamController<SensorTelemetry>.broadcast();

  Stream<SensorTelemetry> get telemetryStream => _telemetryController.stream;
  bool _isConnected = false;

  bool get isConnected => _isConnected;

  Future<void> connectToBroker(String brokerUrl, {String? clientId}) async {
    debugPrint('[EdgeMqttService] Connecting to MQTT broker at $brokerUrl...');
    // Simulated Edge MQTT connection for robust prototyping & edge gateway integration
    await Future.delayed(const Duration(milliseconds: 500));
    _isConnected = true;
    debugPrint('[EdgeMqttService] Connected successfully to MQTT broker.');
  }

  void simulateIncomingTelemetry(SensorTelemetry telemetry) {
    if (!_isConnected) {
      debugPrint(
        '[EdgeMqttService] Warning: Received telemetry while disconnected.',
      );
    }
    _telemetryController.add(telemetry);
  }

  void publishTelemetry(String topic, SensorTelemetry telemetry) {
    if (!_isConnected) {
      debugPrint(
        '[EdgeMqttService] Cannot publish: MQTT broker not connected.',
      );
      return;
    }
    final payload = jsonEncode(telemetry.toJson());
    debugPrint('[EdgeMqttService] Publishing to MQTT topic "$topic": $payload');
  }

  Future<void> disconnect() async {
    _isConnected = false;
    debugPrint('[EdgeMqttService] Disconnected from MQTT broker.');
  }

  void dispose() {
    disconnect();
    _telemetryController.close();
  }
}
