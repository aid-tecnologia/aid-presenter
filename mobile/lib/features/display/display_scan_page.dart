import 'package:aid_presenter/app/providers.dart';
import 'package:aid_presenter/infrastructure/transport/wifi/pairing_info.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// Leitura do QR Code gerado pelo HOST (Wi-Fi/Hotspot).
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
          } on Object catch (error) {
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
