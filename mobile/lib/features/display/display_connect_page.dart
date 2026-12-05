import 'dart:async';

import 'package:aid_presenter/app/providers.dart';
import 'package:aid_presenter/domain/entities/app_preferences.dart';
import 'package:aid_presenter/domain/entities/transport_kind.dart';
import 'package:aid_presenter/infrastructure/transport/bluetooth/bluetooth_transport.dart';
import 'package:aid_presenter/infrastructure/transport/wifi/pairing_info.dart';
import 'package:aid_presenter/shared/protocols/display_transport_source.dart';
import 'package:aid_presenter/shared/protocols/transport_contract.dart'
    as proto;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/app_spacing.dart';

// Mantém `DisplayTransportKind` acessível a quem já importa esta tela.
export 'package:aid_presenter/domain/entities/transport_kind.dart';

/// Única tela de configuração do DISPLAY para todos os transportes.
///
/// Após conectar, navega para `/display/session`, que exibe a apresentação
/// independentemente da origem.
class DisplayConnectPage extends ConsumerStatefulWidget {
  const DisplayConnectPage({
    this.initial = DisplayTransportKind.wifi,
    super.key,
  });

  final DisplayTransportKind initial;

  @override
  ConsumerState<DisplayConnectPage> createState() => _DisplayConnectPageState();
}

class _DisplayConnectPageState extends ConsumerState<DisplayConnectPage> {
  late DisplayTransportKind _kind = widget.initial;
  bool _didApplyDefault = false;

  final _qrController = TextEditingController();
  final _urlController = TextEditingController();
  final _sessionController = TextEditingController();
  final _tokenController = TextEditingController();
  final _codeController = TextEditingController();
  final _relayUrlController = TextEditingController();
  final _relayCodeController = TextEditingController();

  List<BluetoothDeviceInfo> _devices = [];
  String? _address;
  String? _error;
  bool _busy = false;
  AppPreferences _preferences = AppPreferences.defaults;

  @override
  void initState() {
    super.initState();
    _restoreSavedUrl();
    if (_kind == DisplayTransportKind.bluetooth) unawaited(_loadDevices());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didApplyDefault) return;
    _didApplyDefault = true;
    unawaited(_loadPreferences());
  }

  Future<void> _loadPreferences() async {
    final prefs = await ref.read(appPreferencesProvider.future);
    if (!mounted) return;
    _preferences = prefs;
    // Rotas específicas (ex.: /bluetooth/display) definem o transporte
    // desejado; a preferência padrão só vale para a entrada genérica.
    if (widget.initial != DisplayTransportKind.wifi) return;
    if (_kind != widget.initial) return;
    if (prefs.defaultConnection == _kind) return;
    setState(() => _kind = prefs.defaultConnection);
    if (_kind == DisplayTransportKind.bluetooth) unawaited(_loadDevices());
  }

  Future<void> _restoreSavedUrl() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('relay_base_url');
    final url = saved ?? ref.read(relayTransportProvider).baseUrl;
    if (mounted) setState(() => _relayUrlController.text = url);
  }

  @override
  void dispose() {
    _qrController.dispose();
    _urlController.dispose();
    _sessionController.dispose();
    _tokenController.dispose();
    _codeController.dispose();
    _relayUrlController.dispose();
    _relayCodeController.dispose();
    super.dispose();
  }

  void _select(DisplayTransportKind kind) {
    setState(() {
      _kind = kind;
      _error = null;
    });
    if (kind == DisplayTransportKind.bluetooth) unawaited(_loadDevices());
  }

  Future<void> _finish(DisplayTransportSource source) async {
    ref.read(activeDisplayTransportProvider.notifier).select(source);
    if (mounted) context.go('/display/session');
  }

  void _fail(Object error) {
    if (mounted) setState(() => _error = error.toString());
  }

  // --- Wi-Fi / Hotspot ---------------------------------------------------

  Future<void> _connectWifi(PairingInfo info) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final client = ref.read(displayClientProvider);
      client.autoReconnect = _preferences.autoReconnect;
      await client.connect(info);
      await _finish(client);
    } on Object catch (error) {
      _fail(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _connectWifiManual() {
    final url = _urlController.text.trim();
    final token = _tokenController.text.trim();
    if (url.isEmpty || token.isEmpty) {
      setState(() => _error = 'Informe o endereço e o token.');
      return;
    }
    _connectWifi(
      PairingInfo(
        url: url,
        sessionId: _sessionController.text.trim().isEmpty
            ? 'session-manual'
            : _sessionController.text.trim(),
        token: token,
        code: _codeController.text.trim(),
      ),
    );
  }

  // --- Bluetooth ---------------------------------------------------------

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

  Future<void> _connectBluetooth(BluetoothDeviceInfo device) async {
    setState(() {
      _busy = true;
      _error = null;
      _address = device.address;
    });
    final transport = ref.read(bluetoothTransportProvider);
    try {
      await transport.connectToAddress(device.address);
      await _finish(transport);
    } on Object catch (error) {
      _fail(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // --- Relay -------------------------------------------------------------

  Future<void> _connectRelay() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final transport = ref.read(relayTransportProvider);
    try {
      transport.autoReconnect = _preferences.autoReconnect;
      transport.setBaseUrl(_relayUrlController.text);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('relay_base_url', transport.baseUrl);
      final room = await transport.authorize(_relayCodeController.text);
      transport.adoptDisplayRoom(room);
      await transport.connect(
        proto.ConnectionRequest(
          role: proto.DeviceRole.display,
          sessionId: room.sessionId,
          sessionToken: room.sessionToken,
          endpoint: room.displayToken,
        ),
      );
      await _finish(transport);
    } on Object catch (error) {
      _fail(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Entrar como DISPLAY')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  for (final kind in DisplayTransportKind.values)
                    ChoiceChip(
                      label: Text(switch (kind) {
                        DisplayTransportKind.wifi => 'Wi-Fi',
                        DisplayTransportKind.hotspot => 'Hotspot',
                        DisplayTransportKind.bluetooth => 'Bluetooth',
                        DisplayTransportKind.relay => 'Relay',
                      }),
                      selected: _kind == kind,
                      onSelected: (_) => _select(kind),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              switch (_kind) {
                DisplayTransportKind.wifi ||
                DisplayTransportKind.hotspot => _wifiForm(),
                DisplayTransportKind.bluetooth => _bluetoothForm(),
                DisplayTransportKind.relay => _relayForm(),
              },
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.md),
                  child: Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _wifiForm() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        _kind == DisplayTransportKind.hotspot
            ? 'Conecte o tablet à rede do celular e leia o QR Code.'
            : 'Celular e tablet na mesma rede. Leia o QR Code do HOST.',
      ),
      const SizedBox(height: AppSpacing.md),
      FilledButton.icon(
        onPressed: () => context.push('/display/scan'),
        icon: const Icon(Icons.qr_code_scanner),
        label: const Text('Ler QR Code'),
      ),
      const SizedBox(height: AppSpacing.md),
      TextField(
        controller: _qrController,
        maxLines: 3,
        decoration: const InputDecoration(
          hintText: '{"url":"ws://...","token":"...","code":"000000"}',
          border: OutlineInputBorder(),
        ),
      ),
      const SizedBox(height: AppSpacing.sm),
      OutlinedButton(
        onPressed: () {
          try {
            _connectWifi(PairingInfo.fromQr(_qrController.text.trim()));
          } on Object catch (error) {
            _fail(error);
          }
        },
        child: const Text('Conectar pelo QR colado'),
      ),
      const SizedBox(height: AppSpacing.xl),
      const Text('Ou informe manualmente:'),
      const SizedBox(height: AppSpacing.sm),
      TextField(
        controller: _urlController,
        decoration: const InputDecoration(
          labelText: 'Endereço do HOST',
          hintText: 'ws://192.168.18.19:39554/ws',
          border: OutlineInputBorder(),
        ),
      ),
      const SizedBox(height: AppSpacing.sm),
      TextField(
        controller: _sessionController,
        decoration: const InputDecoration(
          labelText: 'ID da sessão',
          border: OutlineInputBorder(),
        ),
      ),
      const SizedBox(height: AppSpacing.sm),
      TextField(
        controller: _tokenController,
        decoration: const InputDecoration(
          labelText: 'Token',
          border: OutlineInputBorder(),
        ),
      ),
      const SizedBox(height: AppSpacing.sm),
      TextField(
        controller: _codeController,
        decoration: const InputDecoration(
          labelText: 'Código (opcional)',
          border: OutlineInputBorder(),
        ),
      ),
      const SizedBox(height: AppSpacing.md),
      FilledButton(
        onPressed: _busy ? null : _connectWifiManual,
        child: const Text('Conectar manualmente'),
      ),
    ],
  );

  Widget _bluetoothForm() {
    final transport = ref.watch(bluetoothTransportProvider);
    return Column(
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
                  // Dentro de um `Wrap` a largura infinita do tema faria cada
                  // botão ocupar a linha inteira; aqui usamos a largura natural.
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                  ),
                  icon: const Icon(Icons.bluetooth),
                  label: Text(device.name),
                  onPressed: _busy ? null : () => _connectBluetooth(device),
                ),
            ],
          ),
        if (_address != null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.md),
            child: Text('MAC: $_address'),
          ),
      ],
    );
  }

  Widget _relayForm() {
    final transport = ref.watch(relayTransportProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.public),
            title: Text('Servidor: ${transport.baseUrl}'),
            subtitle: const Text('Informe o código exibido no celular'),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          controller: _relayUrlController,
          decoration: const InputDecoration(
            labelText: 'Endereço do Relay',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          controller: _relayCodeController,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(
            labelText: 'Código da sala',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        FilledButton(
          onPressed: _busy ? null : _connectRelay,
          child: Text(_busy ? 'Conectando…' : 'Entrar na sala'),
        ),
        const SizedBox(height: AppSpacing.sm),
        OutlinedButton.icon(
          icon: const Icon(Icons.wifi),
          label: const Text('Usar conexão local'),
          onPressed: () => context.go('/devices'),
        ),
      ],
    );
  }
}
