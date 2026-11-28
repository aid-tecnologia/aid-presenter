import 'dart:async';

import 'package:aid_presenter/app/providers.dart';
import 'package:aid_presenter/infrastructure/transport/relay/fallback_policy.dart';
import 'package:aid_presenter/shared/protocols/transport_contract.dart'
    as proto;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/app_spacing.dart';

/// Configuração do DISPLAY pelo Relay.
///
/// A exibição em si acontece no `DisplaySessionPage`, compartilhado por todos
/// os transportes.
class RelayDisplayPage extends ConsumerStatefulWidget {
  const RelayDisplayPage({super.key});

  @override
  ConsumerState<RelayDisplayPage> createState() => _RelayDisplayPageState();
}

class _RelayDisplayPageState extends ConsumerState<RelayDisplayPage> {
  final _urlController = TextEditingController();
  final _codeController = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((prefs) {
      final saved = prefs.getString('relay_base_url');
      final url = saved ?? ref.read(relayTransportProvider).baseUrl;
      if (mounted) setState(() => _urlController.text = url);
    });
  }

  @override
  void dispose() {
    _urlController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _join() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final transport = ref.read(relayTransportProvider);
    try {
      transport.setBaseUrl(_urlController.text);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('relay_base_url', transport.baseUrl);

      final room = await transport.authorize(_codeController.text);
      transport.adoptDisplayRoom(room);
      await transport.connect(
        proto.ConnectionRequest(
          role: proto.DeviceRole.display,
          sessionId: room.sessionId,
          sessionToken: room.sessionToken,
          endpoint: room.displayToken,
        ),
      );
      ref.read(activeDisplayTransportProvider.notifier).select(transport);
      if (mounted) context.go('/display/session');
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
      appBar: AppBar(title: const Text('Relay DISPLAY')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StreamBuilder<proto.ConnectionState>(
                stream: transport.connectionState,
                initialData: transport.lastConnectionState,
                builder: (context, snapshot) {
                  final state = snapshot.data!;
                  final fallback = FallbackPolicy.targetFor(
                    state,
                    error: _error,
                  );
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.public),
                          title: Text('Estado: ${state.name}'),
                          subtitle: Text('Servidor: ${transport.baseUrl}'),
                        ),
                      ),
                      if (fallback != null)
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.sm),
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.wifi),
                            label: const Text('Usar conexão local'),
                            onPressed: () => context.go('/devices'),
                          ),
                        ),
                    ],
                  );
                },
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
              TextField(
                controller: _codeController,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Código da sala',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              FilledButton(
                onPressed: _busy ? null : _join,
                child: Text(_busy ? 'Conectando…' : 'Entrar na sala'),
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
