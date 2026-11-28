import 'dart:async';

import 'package:aid_presenter/app/providers.dart';
import 'package:aid_presenter/infrastructure/transport/bluetooth/bluetooth_transport.dart';
import 'package:aid_presenter/shared/protocols/transport_contract.dart'
    as proto;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';

/// Configuração do DISPLAY por Bluetooth.
///
/// A exibição em si acontece no `DisplaySessionPage`, compartilhado por todos
/// os transportes.
class BluetoothDisplayPage extends ConsumerStatefulWidget {
  const BluetoothDisplayPage({super.key});

  @override
  ConsumerState<BluetoothDisplayPage> createState() =>
      _BluetoothDisplayPageState();
}

class _BluetoothDisplayPageState extends ConsumerState<BluetoothDisplayPage> {
  List<BluetoothDeviceInfo> _devices = [];
  String? _error;
  String? _address;
  bool _connecting = false;

  @override
  void initState() {
    super.initState();
    unawaited(_loadDevices());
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

  Future<void> _connect(BluetoothDeviceInfo device) async {
    setState(() {
      _connecting = true;
      _error = null;
      _address = device.address;
    });
    final transport = ref.read(bluetoothTransportProvider);
    try {
      await transport.connectToAddress(device.address);
      ref.read(activeDisplayTransportProvider.notifier).select(transport);
      if (mounted) context.go('/display/session');
    } on Object catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _connecting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final transport = ref.watch(bluetoothTransportProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Bluetooth DISPLAY')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StreamBuilder<proto.ConnectionState>(
                stream: transport.connectionState,
                initialData: transport.lastConnectionState,
                builder: (context, snapshot) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.bluetooth),
                    title: Text('Estado: ${snapshot.data!.name}'),
                    subtitle: const Text('Selecione o celular pareado abaixo'),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Dispositivos pareados',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              if (_devices.isEmpty)
                const Text('Nenhum dispositivo pareado encontrado.')
              else
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    for (final device in _devices)
                      OutlinedButton.icon(
                        icon: const Icon(Icons.bluetooth),
                        label: Text(device.name),
                        onPressed: _connecting ? null : () => _connect(device),
                      ),
                  ],
                ),
              if (_connecting)
                const Padding(
                  padding: EdgeInsets.only(top: AppSpacing.md),
                  child: Center(child: CircularProgressIndicator()),
                ),
              if (_address != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.md),
                  child: Text('MAC: $_address'),
                ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.md),
                  child: Text(
                    _error!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
