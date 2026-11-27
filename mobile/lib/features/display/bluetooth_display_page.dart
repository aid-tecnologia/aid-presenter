import 'dart:async';

import 'package:aid_presenter/app/providers.dart';
import 'package:aid_presenter/infrastructure/transport/bluetooth/bluetooth_transport.dart';
import 'package:aid_presenter/shared/protocols/presentation_message.dart';
import 'package:aid_presenter/shared/protocols/transport_contract.dart'
    as proto;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_spacing.dart';

/// POC do DISPLAY sobre Bluetooth Classic: recebe comandos por RFCOMM.
class BluetoothDisplayPage extends ConsumerStatefulWidget {
  const BluetoothDisplayPage({super.key});

  @override
  ConsumerState<BluetoothDisplayPage> createState() =>
      _BluetoothDisplayPageState();
}

class _BluetoothDisplayPageState extends ConsumerState<BluetoothDisplayPage> {
  StreamSubscription<PresentationMessage>? _subscription;
  List<BluetoothDeviceInfo> _devices = [];
  int _index = 0;
  String _last = 'Nenhum';
  String? _error;
  String? _lastAddress;
  Timer? _reconnectTimer;
  int _attempts = 0;

  @override
  void initState() {
    super.initState();
    _subscription = ref.read(bluetoothTransportProvider).messages.listen((
      message,
    ) {
      if (!mounted) return;
      setState(() {
        _last = message.type.wireName;
        switch (message.type) {
          case PresentationEvent.slideNext:
            _index++;
          case PresentationEvent.slidePrevious:
            if (_index > 0) _index--;
          case PresentationEvent.slideGoto:
            final target = message.payload['index'];
            if (target is int) _index = target;
          default:
            break;
        }
      });
    });
    _loadDevices();
  }

  Future<void> _loadDevices() async {
    final transport = ref.read(bluetoothTransportProvider);
    if (!await transport.isEnabled()) {
      if (mounted) {
        setState(() => _error = 'Bluetooth desativado neste dispositivo.');
      }
      return;
    }
    final devices = await transport.bondedDevices();
    if (mounted) setState(() => _devices = devices);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _reconnectTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final transport = ref.watch(bluetoothTransportProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Bluetooth DISPLAY')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StreamBuilder<proto.ConnectionState>(
                stream: transport.connectionState,
                initialData: proto.ConnectionState.idle,
                builder: (context, snapshot) {
                  final state = snapshot.data!;
                  if (state == proto.ConnectionState.connected) {
                    _attempts = 0;
                  } else if (_lastAddress != null &&
                      _attempts < 10 &&
                      _reconnectTimer == null) {
                    _attempts++;
                    _reconnectTimer = Timer(const Duration(seconds: 3), () {
                      _reconnectTimer = null;
                      ref
                          .read(bluetoothTransportProvider)
                          .connectToAddress(_lastAddress!);
                    });
                  }
                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.bluetooth),
                      title: Text('Slide $_index'),
                      subtitle: Text('Estado: ${state.name} · $_last'),
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.md),
              const Text('Dispositivos pareados (toque para conectar):'),
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: _devices.isEmpty
                    ? const Center(
                        child: Text(
                          'Nenhum dispositivo pareado. Pare o celular nas configurações do Android.',
                        ),
                      )
                    : ListView(
                        children: [
                          for (final device in _devices)
                            ListTile(
                              leading: const Icon(Icons.phone_android),
                              title: Text(device.name),
                              subtitle: Text(device.address),
                              onTap: () =>
                                  transport.connectToAddress(device.address),
                            ),
                        ],
                      ),
              ),
              if (_error != null)
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
