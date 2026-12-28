import 'package:flutter/foundation.dart';

class SimulationSession {
  final String simulationId;
  final String sourceRealSpaceId;
  final String scenarioName;
  final DateTime startedAt;
  bool isActive;

  SimulationSession({
    required this.simulationId,
    required this.sourceRealSpaceId,
    required this.scenarioName,
    required this.startedAt,
    this.isActive = true,
  });
}

class LiveSimulationService {
  final Map<String, SimulationSession> _activeSimulations = {};

  SimulationSession startSimulation({
    required String realSpaceId,
    required String scenarioName,
  }) {
    final simId = 'sim_${DateTime.now().millisecondsSinceEpoch}';
    final session = SimulationSession(
      simulationId: simId,
      sourceRealSpaceId: realSpaceId,
      scenarioName: scenarioName,
      startedAt: DateTime.now(),
    );
    _activeSimulations[simId] = session;
    debugPrint(
      '[LiveSimulationService] Simulation $simId started for real space $realSpaceId with scenario "$scenarioName".',
    );
    return session;
  }

  bool validateWriteOperation({
    required String simulationId,
    required bool isTargetingRealWorld,
  }) {
    if (isTargetingRealWorld) {
      debugPrint(
        '[LiveSimulationService] SECURITY VIOLATION: Attempted to write simulated data directly to real-world operational space!',
      );
      return false; // Absolute Rule: Simulation never writes directly to real chantier data
    }

    final session = _activeSimulations[simulationId];
    if (session == null || !session.isActive) {
      debugPrint(
        '[LiveSimulationService] Warning: Write attempted in inactive or unknown simulation $simulationId.',
      );
      return false;
    }

    return true; // Allowed within simulation boundary
  }

  void endSimulation(String simulationId) {
    final session = _activeSimulations[simulationId];
    if (session != null) {
      session.isActive = false;
      debugPrint('[LiveSimulationService] Simulation $simulationId ended.');
    }
  }

  SimulationSession? getSimulation(String simulationId) =>
      _activeSimulations[simulationId];
}
