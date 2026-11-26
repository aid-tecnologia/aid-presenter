import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/theme/app_spacing.dart';
import '../../infrastructure/platform/local_server_service.dart';
import '../../infrastructure/transport/wifi/local_server.dart';

/// Tela temporária para executar e registrar as provas de conceito da Fase 0.
class PocScreen extends StatefulWidget {
  const PocScreen({super.key});

  @override
  State<PocScreen> createState() => _PocScreenState();
}

class _PocScreenState extends State<PocScreen> {
  final _server = LocalServer();
  final _remoteController = TextEditingController();
  String _result = 'Nenhum teste executado.';
  bool _serviceRunning = false;

  Future<void> _run(Future<String> Function() action) async {
    try {
      final result = await action();
      if (mounted) setState(() => _result = result);
    } catch (error) {
      if (mounted) setState(() => _result = 'FALHA: $error');
    }
  }

  Future<void> _toggleServer() async {
    try {
      if (_server.isRunning) {
        await _server.stop();
      } else {
        await _server.start();
      }
      if (mounted) setState(() {});
    } catch (error) {
      if (mounted) setState(() => _result = 'FALHA: $error');
    }
  }

  Future<void> _toggleService() async {
    try {
      if (_serviceRunning) {
        await LocalServerServiceApi.stop();
      } else {
        await LocalServerServiceApi.start();
      }
      if (mounted) setState(() => _serviceRunning = !_serviceRunning);
    } catch (error) {
      if (mounted) setState(() => _result = 'FALHA: $error');
    }
  }

  @override
  void dispose() {
    _remoteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final running = _server.isRunning;

    return Scaffold(
      appBar: AppBar(title: const Text('POC — Fase 0')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    children: [
                      Text(
                        running ? 'Servidor ATIVO' : 'Servidor PARADO',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(running ? _server.webSocketUrl : '—'),
                      if (running)
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.md),
                          child: QrImageView(
                            data: _server.webSocketUrl,
                            size: 160,
                            version: QrVersions.auto,
                          ),
                        ),
                      const SizedBox(height: AppSpacing.md),
                      FilledButton(
                        onPressed: _toggleServer,
                        child: Text(
                          running ? 'Parar servidor' : 'Iniciar servidor local',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              OutlinedButton(
                onPressed: _toggleService,
                child: Text(
                  _serviceRunning
                      ? 'Parar foreground service'
                      : 'Iniciar foreground service',
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton(
                onPressed: running ? () => _run(_server.testLoopback) : null,
                child: const Text('Testar loopback neste dispositivo'),
              ),
              const SizedBox(height: AppSpacing.lg),
              TextField(
                controller: _remoteController,
                decoration: const InputDecoration(
                  labelText: 'Endereço do HOST',
                  hintText: 'ws://192.168.18.19:12345',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.url,
              ),
              const SizedBox(height: AppSpacing.sm),
              FilledButton(
                onPressed: () => _run(
                  () => _server.connectAndEcho(_remoteController.text.trim()),
                ),
                child: const Text('Conectar ao HOST remoto'),
              ),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton(
                onPressed: () => context.push('/poc/pdf'),
                child: const Text('Testar renderização de PDF'),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Resultado', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: AppSpacing.xs),
              SelectableText(_result),
            ],
          ),
        ),
      ),
    );
  }
}
