import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';

/// Escolha do papel do dispositivo na conexão local.
class DevicesPage extends ConsumerWidget {
  const DevicesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dispositivos')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Escolha como se conectar',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: AppSpacing.sm),
              const Text('Nas conexões locais, você não precisa de internet.'),
              const SizedBox(height: AppSpacing.xl),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.phone_android),
                  title: const Text('Criar sessão (HOST)'),
                  subtitle: const Text('Este celular controla a apresentação'),
                  trailing: const Icon(Icons.arrow_forward),
                  onTap: () => context.push('/host/session'),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.tablet_android),
                  title: const Text('Entrar como DISPLAY'),
                  subtitle: const Text('Este dispositivo exibe a apresentação'),
                  trailing: const Icon(Icons.arrow_forward),
                  onTap: () => context.push('/display/entry'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
