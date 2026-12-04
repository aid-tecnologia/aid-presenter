import 'package:aid_presenter/app/providers.dart';
import 'package:aid_presenter/shared/models/presentation_descriptor.dart';
import 'package:aid_presenter/infrastructure/platform/local_server_service.dart';
import 'package:aid_presenter/infrastructure/transport/wifi/wifi_host_session.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/theme/app_spacing.dart';

/// HOST: inicia o servidor, exibe QR Code e aguarda o DISPLAY.
class HostSessionPage extends ConsumerStatefulWidget {
  const HostSessionPage({super.key});

  @override
  ConsumerState<HostSessionPage> createState() => _HostSessionPageState();
}

class _HostSessionPageState extends ConsumerState<HostSessionPage> {
  late final WifiHostSession _session;
  String? _error;

  @override
  void initState() {
    super.initState();
    _session = ref.read(hostSessionProvider);
    _session
        .start()
        .then((_) {
          // O servidor sobe de forma assíncrona; sem este rebuild o QR Code
          // continuaria escondido atrás de "Iniciando servidor…".
          if (mounted) setState(() {});
        })
        .catchError((error) {
          if (mounted) setState(() => _error = error.toString());
        });
  }

  Future<void> _startPresentation() async {
    final presentations = await ref
        .read(presentationRepositoryProvider)
        .getAll();
    if (presentations.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Crie uma apresentação antes de iniciar.'),
          ),
        );
      }
      return;
    }
    if (!mounted) return;

    final repository = ref.read(presentationRepositoryProvider);
    final mediaRepository = ref.read(mediaRepositoryProvider);
    final presentation = presentations.first;
    final items = await repository.getItems(presentation.id);
    final assets = await mediaRepository.getAll();

    final descriptors = <SlideAssetDescriptor>[];
    final assetPaths = <String, String>{};
    for (final item in items) {
      final asset = assets.where((a) => a.id == item.mediaAssetId).toList();
      if (asset.isEmpty) continue;
      final media = asset.first;
      assetPaths[media.id] = media.localPath;
      descriptors.add(
        SlideAssetDescriptor(
          assetId: media.id,
          name: media.name,
          type: media.isPdf ? 'pdf' : 'image',
          url: _session.fileUrl(media.id),
          checksum: media.checksum,
          pageCount: media.pageCount,
          pageStart: item.pageStart,
          pageEnd: item.pageEnd,
        ),
      );
    }

    final descriptor = PresentationDescriptor(
      id: presentation.id,
      name: presentation.name,
      items: descriptors,
      initialIndex: presentation.lastSlideIndex,
    );
    await _session.startPresentation(descriptor, assetPaths);
    if (mounted) context.push('/host/control/${descriptor.id}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Conectar dispositivo')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: StreamBuilder<int>(
            stream: _session.displayCounts,
            initialData: _session.connectedDisplayCount,
            builder: (context, snapshot) {
              final count = snapshot.data ?? 0;
              final connected = count > 0;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        children: [
                          Text(switch (count) {
                            0 => 'Aguardando conexão…',
                            1 => 'Tablet conectado',
                            _ => '$count tablets conectados',
                          }, style: Theme.of(context).textTheme.titleLarge),
                          if (connected) ...[
                            const SizedBox(height: AppSpacing.xs),
                            const Text(
                              'Todos os displays mostram o mesmo slide.',
                              textAlign: TextAlign.center,
                            ),
                          ],
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            _session.isRunning
                                ? _session.webSocketUrl
                                : 'Iniciando servidor…',
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (_session.isRunning)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          children: [
                            QrImageView(
                              data: _session.qrPayload,
                              size: 180,
                              version: QrVersions.auto,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            const Text('Ou digite o código'),
                            Text(
                              _session.credentials.code,
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            const Text(
                              'Cada tablet pode usar o mesmo QR Code ou código.',
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            const Text(
                              'Dados do pareamento (copie para o tablet):',
                            ),
                            SelectableText(
                              _session.qrPayload,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (_error != null) Text('Erro: $_error'),
                  const SizedBox(height: AppSpacing.md),
                  OutlinedButton(
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      try {
                        await LocalServerServiceApi.requestBatteryOptimizationsExemption();
                      } on Object {
                        if (mounted) {
                          messenger.showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Não foi possível alterar a otimização de bateria.',
                              ),
                            ),
                          );
                        }
                      }
                    },
                    child: const Text('Ignorar otimizações de bateria'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  FilledButton(
                    onPressed: connected ? _startPresentation : null,
                    child: const Text('Iniciar apresentação'),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
