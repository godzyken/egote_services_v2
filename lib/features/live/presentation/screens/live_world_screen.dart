import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../domain/models/live_protocol.dart';
import '../../domain/providers/live_providers.dart';

class LiveWorldScreen extends ConsumerStatefulWidget {
  const LiveWorldScreen({super.key});

  @override
  ConsumerState<LiveWorldScreen> createState() => _LiveWorldScreenState();
}

class _LiveWorldScreenState extends ConsumerState<LiveWorldScreen> {
  final TextEditingController _urlController = TextEditingController(
    text: 'wss://echo.websocket.events',
  );
  final TextEditingController _spaceController = TextEditingController(
    text: 'space_chantier_01',
  );

  bool _isConnected = false;
  final List<String> _logs = [];
  final List<Map<String, dynamic>> _equipmentStates = [
    {
      'id': 'equip_pac_01',
      'name': 'Pompe à Chaleur (PAC)',
      'status': 'actif',
      'temp': '45°C',
    },
    {
      'id': 'equip_ballon_01',
      'name': 'Ballon d\'Eau Chaude',
      'status': 'chauffage',
      'temp': '60°C',
    },
    {'id': 'equip_vanne_01', 'name': 'Vanne Principale', 'status': 'ouverte'},
  ];

  @override
  void dispose() {
    _urlController.dispose();
    _spaceController.dispose();
    super.dispose();
  }

  Future<void> _toggleConnection() async {
    final service = ref.read(liveWebSocketServiceProvider);
    if (_isConnected) {
      await service.disconnect();
      setState(() {
        _isConnected = false;
        _logs.add('[Système] Déconnecté de l\'espace ${_spaceController.text}');
      });
    } else {
      try {
        setState(() {
          _logs.add('[Système] Connexion à ${_urlController.text}...');
        });
        await service.connect(
          _urlController.text,
          spaceId: _spaceController.text,
        );
        setState(() {
          _isConnected = true;
          _logs.add('[Système] Connecté à l\'espace ${_spaceController.text}');
        });

        // Listen to events
        service.events.listen((event) {
          if (mounted) {
            setState(() {
              _logs.add(
                '[Événement] ${event.event} sur ${event.objectId ?? "monde"} par ${event.actorId}',
              );
            });
          }
        });
      } catch (e) {
        setState(() {
          _logs.add('[Erreur] Échec de connexion : $e');
        });
      }
    }
  }

  void _sendEquipmentAction(String equipmentId, String actionName) {
    if (!_isConnected) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez d\'abord vous connecter à un espace live.'),
        ),
      );
      return;
    }

    const uuid = Uuid();
    final command = LiveCommand(
      type: 'world.object.set_state',
      requestId: uuid.v4(),
      spaceId: _spaceController.text,
      objectId: equipmentId,
      payload: {
        'action': actionName,
        'timestamp': DateTime.now().toIso8601String(),
      },
    );

    ref.read(liveWebSocketServiceProvider).sendCommand(command);
    setState(() {
      _logs.add(
        '[Commande envoyée] ${command.type} -> $equipmentId ($actionName)',
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Egote Live World — Pièce Technique'),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Chip(
                avatar: CircleAvatar(
                  backgroundColor: _isConnected ? Colors.green : Colors.red,
                ),
                label: Text(_isConnected ? 'En direct' : 'Déconnecté'),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left Column: Connection & Equipment Room State
            Expanded(
              flex: 3,
              child: ListView(
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Configuration de la Session',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _urlController,
                            decoration: const InputDecoration(
                              labelText: 'URL WebSocket / Gateway',
                              border: OutlineInputBorder(),
                            ),
                            enabled: !_isConnected,
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _spaceController,
                            decoration: const InputDecoration(
                              labelText: 'ID de l\'Espace (Space ID)',
                              border: OutlineInputBorder(),
                            ),
                            enabled: !_isConnected,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: _toggleConnection,
                            icon: Icon(
                              _isConnected ? Icons.cloud_off : Icons.cloud_done,
                            ),
                            label: Text(
                              _isConnected
                                  ? 'Quitter l\'Espace'
                                  : 'Rejoindre l\'Espace 3D',
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _isConnected
                                  ? Colors.redAccent
                                  : Colors.teal,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Équipements de la Pièce Technique (Jumeau Numérique)',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ..._equipmentStates.map(
                    (eq) => Card(
                      margin: const EdgeInsets.only(bottom: 8.0),
                      child: ListTile(
                        leading: const Icon(
                          Icons.engineering,
                          color: Colors.teal,
                        ),
                        title: Text(eq['name']),
                        subtitle: Text(
                          'État : ${eq['status']} ${eq.containsKey('temp') ? "| T°: ${eq['temp']}" : ""}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ElevatedButton(
                              onPressed: () =>
                                  _sendEquipmentAction(eq['id'], 'toggle'),
                              child: const Text('Modifier'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            // Right Column: Live Event Log / Activity Stream
            Expanded(
              flex: 2,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Journal Temps Réel (Live Events & Logs)',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Divider(),
                      Expanded(
                        child: ListView.builder(
                          itemCount: _logs.length,
                          itemBuilder: (context, index) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 4.0,
                              ),
                              child: Text(
                                _logs[index],
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 12,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
