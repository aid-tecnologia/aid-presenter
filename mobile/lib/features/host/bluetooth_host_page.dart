import 'dart:async';

import 'package:aid_presenter/app/providers.dart';
import 'package:aid_presenter/shared/protocols/presentation_message.dart';
import 'package:aid_presenter/shared/protocols/transport_contract.dart'
    as proto;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_spacing.dart';

/// POC do HOST sobre Bluetooth Classic: envia comandos por RFCOMM.
class BluetoothHostPage extends ConsumerStatefulWidget {
  const BluetoothHostPage({super.key});

  @override
  ConsumerState<BluetoothHostPage> createState() => _BluetoothHostPageState();
}

class _BluetoothHostPageState extends ConsumerState<BluetoothHostPage> {
  final _indexController = TextEditingController(text: '0');
  int _sequence = 0;
  String _lastCommand = 'Nenhum';
  Timer? _heartbeat;

  @override
  void initState() {
    super.initState();
    _heartbeat = Timer.periodic(const Duration(seconds: 10), (_) {
      unawaited(_send(PresentationEvent.heartbeat, silent: true));
    });
  }

  @override
  void dispose() {
    _heartbeat?.cancel();
    _indexController.dispose();
    super.dispose();
  }

  Future<void> _send(
    PresentationEvent type, {
    int? index,
    bool silent = false,
  }) async {
    final message = PresentationMessage(
      version: PresentationMessage.currentVersion,
      type: type,
      sessionId: 'bluetooth-local',
      deviceId: 'HOST',
      sessionToken: 'bluetooth-token',
      sequence: ++_sequence,
      timestamp: DateTime.now().millisecondsSinceEpoch,
      payload: index == null ? const {} : {'index': index},
    );
    await ref.read(bluetoothTransportProvider).send(message);
    if (mounted && !silent) setState(() => _lastCommand = type.wireName);
  }

  @override
  Widget build(BuildContext context) {
    final transport = ref.watch(bluetoothTransportProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Bluetooth HOST')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StreamBuilder<proto.ConnectionState>(
                stream: transport.connectionState,
                initialData: proto.ConnectionState.idle,
                builder: (context, snapshot) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.bluetooth),
                    title: Text('Estado: ${snapshot.data!.name}'),
                    subtitle: const Text('RFCOMM / SPP — comandos e metadados'),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              FilledButton(
                onPressed: () => transport.startServer(),
                child: const Text('Iniciar servidor'),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _send(PresentationEvent.slidePrevious),
                      child: const Text('Anterior'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => _send(PresentationEvent.slideNext),
                      child: const Text('Próximo'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _indexController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Índice do slide',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton(
                onPressed: () => _send(
                  PresentationEvent.slideGoto,
                  index: int.tryParse(_indexController.text) ?? 0,
                ),
                child: const Text('Ir para slide'),
              ),
              const Spacer(),
              Text('Último comando: $_lastCommand'),
            ],
          ),
        ),
      ),
    );
  }
}
