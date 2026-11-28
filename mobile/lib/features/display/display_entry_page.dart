import 'package:aid_presenter/app/providers.dart';
import 'package:aid_presenter/infrastructure/transport/wifi/pairing_info.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/theme/app_spacing.dart';

/// DISPLAY: lê o QR Code do HOST ou informa os dados manualmente.
class DisplayEntryPage extends ConsumerStatefulWidget {
  const DisplayEntryPage({super.key});

  @override
  ConsumerState<DisplayEntryPage> createState() => _DisplayEntryPageState();
}

class _DisplayEntryPageState extends ConsumerState<DisplayEntryPage> {
  final _qrController = TextEditingController();
  final _urlController = TextEditingController();
  final _sessionController = TextEditingController();
  final _tokenController = TextEditingController();
  final _codeController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _qrController.dispose();
    _urlController.dispose();
    _sessionController.dispose();
    _tokenController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _connect(PairingInfo info) async {
    try {
      final client = ref.read(displayClientProvider);
      await client.connect(info);
      ref.read(activeDisplayTransportProvider.notifier).select(client);
      if (mounted) context.go('/display/session');
    } catch (error) {
      if (mounted) setState(() => _error = 'Falha na conexão: $error');
    }
  }

  void _connectManual() {
    final url = _urlController.text.trim();
    final token = _tokenController.text.trim();
    if (url.isEmpty || token.isEmpty) {
      setState(() => _error = 'Informe o endereço e o token.');
      return;
    }
    _connect(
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Parear dispositivo')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Leve suas ideias para a tela grande.',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: AppSpacing.md),
              const Text(
                'No celular, abra “Conectar dispositivo” e leia o QR Code.',
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton.icon(
                onPressed: () => context.push('/display/scan'),
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('Ler QR Code'),
              ),
              const SizedBox(height: AppSpacing.lg),
              const Text('Ou cole os dados do QR Code:'),
              const SizedBox(height: AppSpacing.sm),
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
                    _connect(PairingInfo.fromQr(_qrController.text.trim()));
                  } catch (error) {
                    setState(() => _error = 'Dados inválidos: $error');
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
              const SizedBox(height: AppSpacing.sm),
              FilledButton(
                onPressed: _connectManual,
                child: const Text('Conectar manualmente'),
              ),
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Leitura do QR Code gerado pelo HOST.
class DisplayScanPage extends ConsumerWidget {
  const DisplayScanPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ler QR Code')),
      body: MobileScanner(
        onDetect: (capture) async {
          final value = capture.barcodes.isEmpty
              ? null
              : capture.barcodes.first.rawValue;
          if (value == null) return;
          try {
            final info = PairingInfo.fromQr(value);
            final client = ref.read(displayClientProvider);
            await client.connect(info);
            ref.read(activeDisplayTransportProvider.notifier).select(client);
            if (context.mounted) context.go('/display/session');
          } catch (error) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Falha ao parear: $error')),
              );
            }
          }
        },
      ),
    );
  }
}
