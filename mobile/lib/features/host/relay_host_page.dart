import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:aid_presenter/app/providers.dart';
import 'package:aid_presenter/domain/usecases/presentation_session_recorder.dart';
import 'package:aid_presenter/features/presentation/host_ink_preview.dart';
import 'package:aid_presenter/features/presentation/presentation_timer_bar.dart';
import 'package:aid_presenter/shared/models/presentation_descriptor.dart';
import 'package:aid_presenter/infrastructure/transport/relay/fallback_policy.dart';
import 'package:aid_presenter/infrastructure/transport/relay/relay_transport.dart';
import 'package:aid_presenter/shared/protocols/presentation_message.dart';
import 'package:aid_presenter/shared/protocols/transport_contract.dart'
    as proto;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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
  final _indexController = TextEditingController(text: '0');
  RelayRoom? _room;
  String? _error;
  String _lastCommand = 'Nenhum';
  int _index = 0;
  String _transferStatus = '';
  bool _transferring = false;
  bool _busy = false;
  Timer? _syncTimer;
  String? _previewPath;
  int _previewPage = 1;
  bool _previewIsPdf = true;
  String? _presentationId;
  PresentationSessionRecorder? _recorder;
  int _totalSlides = 0;

  @override
  void initState() {
    super.initState();
    _recorder = PresentationSessionRecorder(
      ref.read(presentationHistoryRepositoryProvider),
    );
    SharedPreferences.getInstance().then((prefs) {
      final saved = prefs.getString('relay_base_url');
      if (saved != null && mounted) {
        setState(() => _urlController.text = saved);
      }
    });
    _syncTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      unawaited(_sendSync());
    });
    unawaited(_loadPreview());
  }

  void _changeIndex(int delta) {
    final current = int.tryParse(_indexController.text) ?? 0;
    final next = (current + delta).clamp(0, 9999);
    setState(() => _indexController.text = '$next');
  }

  Future<void> _loadPreview() async {
    final repository = ref.read(presentationRepositoryProvider);
    final presentations = await repository.getAll();
    if (presentations.isEmpty) return;
    final items = await repository.getItems(presentations.first.id);
    final assets = await ref.read(mediaRepositoryProvider).getAll();
    if (items.isEmpty || !mounted) return;
    final item = items.first;
    final asset = assets.where((a) => a.id == item.mediaAssetId).firstOrNull;
    if (asset == null) return;
    setState(() {
      _presentationId = presentations.first.id;
      _previewPath = asset.localPath;
      _previewPage = item.pageStart;
      _previewIsPdf = asset.isPdf;
    });
  }

  @override
  void dispose() {
    unawaited(_recorder?.finish(lastSlideIndex: _index));
    _syncTimer?.cancel();
    _urlController.dispose();
    _indexController.dispose();
    super.dispose();
  }

  Future<void> _sendSync() async {
    if (_room == null) return;
    try {
      await ref
          .read(relayTransportProvider)
          .sendEvent(PresentationEvent.syncState, payload: {'index': _index});
    } on Object {
      // Sem conexão: o próximo ciclo tenta novamente.
    }
  }

  Future<void> _sendCommand(PresentationEvent type) async {
    switch (type) {
      case PresentationEvent.slideNext:
        _index = _clampIndex(_index + 1);
      case PresentationEvent.slidePrevious:
        _index = _clampIndex(_index - 1);
      case PresentationEvent.slideGoto:
        _index = _clampIndex(int.tryParse(_indexController.text) ?? 0);
      default:
        break;
    }
    unawaited(_recorder?.updateSlide(_index));
    final transport = ref.read(relayTransportProvider);
    try {
      await transport.sendEvent(type, index: _index);
      await _sendSync();
      if (mounted) setState(() => _lastCommand = type.wireName);
    } on Object catch (error) {
      if (mounted) setState(() => _error = error.toString());
    }
  }

  int _clampIndex(int value) {
    if (value < 0) return 0;
    if (_totalSlides > 0) return value.clamp(0, _totalSlides - 1);
    return value;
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

  /// Envia a apresentação e seus arquivos em blocos pelo próprio Relay.
  Future<void> _startPresentation() async {
    setState(() => _transferring = true);
    final transport = ref.read(relayTransportProvider);
    try {
      final repository = ref.read(presentationRepositoryProvider);
      final mediaRepository = ref.read(mediaRepositoryProvider);
      final presentations = await repository.getAll();
      if (presentations.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Crie uma apresentação antes.')),
          );
        }
        return;
      }

      final presentation = presentations.first;
      final items = await repository.getItems(presentation.id);
      final assets = await mediaRepository.getAll();
      final paths = <String, String>{
        for (final asset in assets) asset.id: asset.localPath,
      };

      final descriptors = <SlideAssetDescriptor>[];
      for (final item in items) {
        final asset = assets.where((a) => a.id == item.mediaAssetId).toList();
        if (asset.isEmpty) continue;
        descriptors.add(
          SlideAssetDescriptor(
            assetId: asset.first.id,
            name: asset.first.name,
            type: asset.first.isPdf ? 'pdf' : 'image',
            url: '',
            checksum: asset.first.checksum,
            pageCount: asset.first.pageCount,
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

      await transport.sendEvent(
        PresentationEvent.presentationChanged,
        payload: descriptor.toJson(),
      );

      const chunkSize = 2000;
      for (final slideAsset in descriptors) {
        final path = paths[slideAsset.assetId];
        if (path == null) continue;
        final bytes = await File(path).readAsBytes();
        final chunks = <String>[];
        for (var offset = 0; offset < bytes.length; offset += chunkSize) {
          final end = (offset + chunkSize).clamp(0, bytes.length);
          chunks.add(base64Encode(bytes.sublist(offset, end)));
        }
        for (var i = 0; i < chunks.length; i++) {
          if (mounted) {
            setState(
              () => _transferStatus =
                  '${slideAsset.name}: ${i + 1}/${chunks.length}',
            );
          }
          await transport.sendEvent(
            PresentationEvent.transferProgress,
            payload: {
              'assetId': slideAsset.assetId,
              'chunkIndex': i,
              'totalChunks': chunks.length,
              'data': chunks[i],
            },
          );
        }
        await transport.sendEvent(
          PresentationEvent.transferComplete,
          payload: {
            'assetId': slideAsset.assetId,
            'name': slideAsset.name,
            'type': slideAsset.type,
            'checksum': slideAsset.checksum,
            'pageCount': slideAsset.pageCount,
            'pageStart': slideAsset.pageStart,
            'pageEnd': slideAsset.pageEnd,
          },
        );
      }
      _index = descriptor.initialIndex;
      _totalSlides = descriptor.totalSlides;
      await transport.sendEvent(PresentationEvent.slideGoto, index: _index);
      unawaited(
        _recorder?.start(
          presentationId: presentation.id,
          presentationName: presentation.name,
          totalSlides: descriptor.totalSlides,
          initialIndex: descriptor.initialIndex,
        ),
      );
      if (mounted) setState(() => _transferStatus = 'Transferência concluída');
    } catch (error) {
      if (mounted) setState(() => _transferStatus = 'Falha: $error');
    } finally {
      if (mounted) setState(() => _transferring = false);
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
              FilledButton(
                onPressed: _busy ? null : _create,
                child: Text(_busy ? 'Conectando…' : 'Criar sala e conectar'),
              ),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton(
                onPressed: _room == null || _transferring
                    ? null
                    : _startPresentation,
                child: const Text('Iniciar apresentação (envia arquivos)'),
              ),
              if (_transferStatus.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: Text(_transferStatus),
                ),
              if (_presentationId != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.md),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: PresentationTimerBar(
                      presentationId: _presentationId!,
                      slideIndex: _index,
                    ),
                  ),
                ),
              if (_previewPath != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.md),
                  child: HostInkPreview(
                    assetPath: _previewPath!,
                    pageNumber: _previewPage,
                    isPdf: _previewIsPdf,
                    onStroke: (stroke) => unawaited(
                      ref
                          .read(relayTransportProvider)
                          .sendEvent(
                            PresentationEvent.inkStroke,
                            payload: stroke.toPayload(),
                          ),
                    ),
                  ),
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
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () =>
                            _sendCommand(PresentationEvent.slidePrevious),
                        child: const Text('Anterior'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: FilledButton(
                        onPressed: () =>
                            _sendCommand(PresentationEvent.slideNext),
                        child: const Text('Próximo'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      tooltip: 'Diminuir índice',
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed: () => _changeIndex(-1),
                    ),
                    Text(
                      'Slide ${_indexController.text}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    IconButton(
                      tooltip: 'Aumentar índice',
                      icon: const Icon(Icons.add_circle_outline),
                      onPressed: () => _changeIndex(1),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton(
                  onPressed: () => _sendCommand(PresentationEvent.slideGoto),
                  child: const Text('Ir para slide'),
                ),
                const SizedBox(height: AppSpacing.md),
                Text('Último comando: $_lastCommand · Slide $_index'),
              ],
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
}
