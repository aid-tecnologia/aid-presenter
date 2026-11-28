import 'package:aid_presenter/infrastructure/transport/wifi/connectivity_info.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';

/// Escolha do meio de conexão e do papel do dispositivo (spec 04).
class DevicesPage extends ConsumerWidget {
  const DevicesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Conectar dispositivo')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FutureBuilder<LocalConnectionKind>(
                future: ConnectivityInfo.classify(),
                builder: (context, snapshot) {
                  final kind = snapshot.data ?? LocalConnectionKind.unavailable;
                  final label = switch (kind) {
                    LocalConnectionKind.wifi => 'Wi-Fi local disponível',
                    LocalConnectionKind.hotspot => 'Hotspot detectado',
                    LocalConnectionKind.unavailable =>
                      'Nenhuma rede local detectada',
                  };
                  return Card(
                    child: ListTile(
                      leading: Icon(
                        kind == LocalConnectionKind.unavailable
                            ? Icons.wifi_off
                            : Icons.wifi,
                      ),
                      title: Text(label),
                      subtitle: const Text(
                        'Nas conexões locais, você não precisa de internet.',
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.xl),
              const Text(
                'Escolha como se conectar',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: AppSpacing.md),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.wifi),
                  title: const Text('Wi-Fi local'),
                  subtitle: const Text('Celular e tablet na mesma rede'),
                  trailing: const Icon(Icons.arrow_forward),
                  onTap: () => _showRoleSheet(context, hotspot: false),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.router),
                  title: const Text('Hotspot'),
                  subtitle: const Text('REDE CRIADA PELO CELULAR'),
                  trailing: const Icon(Icons.arrow_forward),
                  onTap: () => _showRoleSheet(context, hotspot: true),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.bluetooth),
                  title: const Text('Bluetooth'),
                  subtitle: const Text('COMANDOS POR RFCOMM'),
                  trailing: const Icon(Icons.arrow_forward),
                  onTap: () => _showBluetoothSheet(context),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.public),
                  title: const Text('Internet'),
                  subtitle: const Text('VIA RELAY — MESMA REDE OU REDES DISTINTAS'),
                  trailing: const Icon(Icons.arrow_forward),
                  onTap: () => _showRelaySheet(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showBluetoothSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Conectar por Bluetooth',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.md),
              const Text(
                '1. Pareie os dois dispositivos nas configurações do Android.\n'
                '2. No celular, inicie o servidor e envie a apresentação.\n'
                '3. No tablet, selecione o celular pareado para receber.\n'
                '4. Slides e comandos trafegam pelo próprio Bluetooth.',
              ),
              const SizedBox(height: AppSpacing.lg),
              ListTile(
                leading: const Icon(Icons.phone_android),
                title: const Text('Criar sessão (HOST)'),
                onTap: () {
                  final router = GoRouter.of(context);
                  Navigator.pop(context);
                  router.push('/bluetooth/host');
                },
              ),
              ListTile(
                leading: const Icon(Icons.tablet_android),
                title: const Text('Entrar como DISPLAY'),
                onTap: () {
                  final router = GoRouter.of(context);
                  Navigator.pop(context);
                  router.push('/display/connect?transport=bluetooth');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showRelaySheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Conectar pelo Relay',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.md),
              const Text(
                '1. Os dois dispositivos precisam de conexão com a internet.\n'
                '2. No celular, crie uma sala e copie o código.\n'
                '3. No tablet, informe o código e entre na sala.\n'
                '4. Comandos e slides trafegam pelo Relay.',
              ),
              const SizedBox(height: AppSpacing.lg),
              ListTile(
                leading: const Icon(Icons.phone_android),
                title: const Text('Criar sessão (HOST)'),
                onTap: () {
                  final router = GoRouter.of(context);
                  Navigator.pop(context);
                  router.push('/relay/host');
                },
              ),
              ListTile(
                leading: const Icon(Icons.tablet_android),
                title: const Text('Entrar como DISPLAY'),
                onTap: () {
                  final router = GoRouter.of(context);
                  Navigator.pop(context);
                  router.push('/display/connect?transport=relay');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showRoleSheet(BuildContext context, {required bool hotspot}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                hotspot ? 'Conectar por Hotspot' : 'Conectar por Wi-Fi local',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (hotspot) ...[
                const SizedBox(height: AppSpacing.md),
                const Text(
                  '1. Ative o ponto de acesso no celular.\n'
                  '2. Conecte o tablet à rede do celular.\n'
                  '3. Volte ao app e crie a sessão no celular.\n'
                  '4. Leia o QR Code ou informe os dados no tablet.',
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              ListTile(
                leading: const Icon(Icons.phone_android),
                title: const Text('Criar sessão (HOST)'),
                subtitle: const Text(
                  'Este dispositivo controla a apresentação',
                ),
                onTap: () {
                  final router = GoRouter.of(context);
                  Navigator.pop(context);
                  router.push('/host/session');
                },
              ),
              ListTile(
                leading: const Icon(Icons.tablet_android),
                title: const Text('Entrar como DISPLAY'),
                subtitle: const Text('Este dispositivo exibe a apresentação'),
                onTap: () {
                  final router = GoRouter.of(context);
                  Navigator.pop(context);
                  router.push(
                    '/display/connect?transport=${hotspot ? 'hotspot' : 'wifi'}',
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
