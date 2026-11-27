import 'dart:async';

import 'package:aid_presenter/app/providers.dart';
import 'package:aid_presenter/infrastructure/transport/relay/relay_transport.dart';
import 'package:aid_presenter/shared/protocols/transport_contract.dart'
    as proto;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/app_spacing.dart';

/// HOST: cria uma sala no Relay e conecta para aguardar o DISPLAY.
class RelayHostPage extends ConsumerStatefulWidget {
  const RelayHostPage({super.key});

  @override
  ConsumerState<RelayHostPage> createState() => _RelayHostPageState();
}

class _RelayHostPageState extends ConsumerState<RelayHostPage> {
  final _urlController = TextEditingController(
    text: RelayTransport.defaultBaseUrl,
  );
  RelayRoom? _room;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((prefs) {
      final saved = prefs.getString('relay_base_url');
      if (saved != null && mounted) {
        setState(() => _urlController.text = saved);
      }
    });
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final transport = ref.read(relayTransportProvider);
    try {
      transport.setBaseUrl(_urlController.text);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('relay_base_url', transport.baseUrl);

      final room = await transport.createRoom();
      transport.adoptHostRoom(room);
      await transport.connect(
        proto.ConnectionRequest(
          role: proto.DeviceRole.host,
          sessionId: room.sessionId,
          sessionToken: room.sessionToken,
          endpoint: room.hostToken,
        ),
      );
      if (mounted) setState(() => _room = room);
    } on Object catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final transport = ref.watch(relayTransportProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Relay HOST')),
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
                    leading: const Icon(Icons.public),
                    title: Text('Estado: ${snapshot.data!.name}'),
                    subtitle: Text('Servidor: ${transport.baseUrl}'),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _urlController,
                decoration: const InputDecoration(
                  labelText: 'Endereço do Relay',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              FilledButton(
                onPressed: _busy ? null : _create,
                child: Text(_busy ? 'Conectando…' : 'Criar sala e conectar'),
              ),
              if (_room != null) ...[
                const SizedBox(height: AppSpacing.lg),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Text('Código da sala'),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          _room!.code,
                          style: Theme.of(context).textTheme.displayMedium,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        OutlinedButton.icon(
                          icon: const Icon(Icons.copy),
                          label: const Text('Copiar código'),
                          onPressed: () {
                            unawaited(
                              Clipboard.setData(
                                ClipboardData(text: _room!.code),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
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
