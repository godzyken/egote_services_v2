import 'package:egote_services_v2/features/observability/domain/entities/graph_edge.dart';
import 'package:egote_services_v2/features/observability/domain/entities/graph_node.dart';
import 'package:egote_services_v2/features/observability/domain/entities/trial.dart';
import 'package:egote_services_v2/features/observability/domain/value_objects/edge_type.dart';
import 'package:egote_services_v2/features/observability/domain/value_objects/node_type.dart';
import 'package:egote_services_v2/features/observability/domain/value_objects/provenance.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Graph Engineering Observability Tests', () {
    test('GraphNode serialization and equality', () {
      final now = DateTime.now();
      final node = GraphNode(
        id: 'node_1',
        label: 'Devis #123',
        type: NodeType.devis,
        provenance: const Provenance(source: 'user_action'),
        metadata: {'amount': 1500.0},
        createdAt: now,
      );

      final json = node.toJson();
      final reconstructed = GraphNode.fromJson(json);

      expect(reconstructed, equals(node));
      expect(reconstructed.id, equals('node_1'));
      expect(reconstructed.label, equals('Devis #123'));
      expect(reconstructed.type, equals(NodeType.devis));
      expect(reconstructed.provenance.source, equals('user_action'));
      expect(reconstructed.metadata['amount'], equals(1500.0));
    });

    test('GraphEdge factory and serialization', () {
      final edge = GraphEdge.create(
        sourceId: 'devis_123',
        targetId: 'chantier_456',
        type: EdgeType.triggers,
        weight: 1.0,
        meta: {'converted': true},
      );

      final json = edge.toJson();
      final reconstructed = GraphEdge.fromJson(json);

      expect(reconstructed, equals(edge));
      expect(reconstructed.sourceId, equals('devis_123'));
      expect(reconstructed.targetId, equals('chantier_456'));
      expect(reconstructed.type, equals(EdgeType.triggers));
      expect(reconstructed.metadata['converted'], isTrue);
    });

    test('Trial serialization and equality', () {
      final now = DateTime.now();
      final trial = Trial(
        id: 'trial_001',
        ruleName: 'AuthSecurityRule',
        success: true,
        message: 'Token verified successfully',
        nodeIds: ['user_001'],
        timestamp: now,
      );

      final json = trial.toJson();
      final reconstructed = Trial.fromJson(json);

      expect(reconstructed, equals(trial));
      expect(reconstructed.id, equals('trial_001'));
      expect(reconstructed.ruleName, equals('AuthSecurityRule'));
      expect(reconstructed.success, isTrue);
      expect(reconstructed.nodeIds, contains('user_001'));
    });
  });
}
