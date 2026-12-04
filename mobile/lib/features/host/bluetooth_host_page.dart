import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:aid_presenter/app/providers.dart';
import 'package:aid_presenter/domain/usecases/presentation_session_recorder.dart';
import 'package:aid_presenter/features/presentation/host_ink_preview.dart';
import 'package:aid_presenter/features/presentation/presentation_timer_bar.dart';
import 'package:aid_presenter/shared/models/presentation_descriptor.dart';
import 'package:aid_presenter/shared/protocols/presentation_message.dart';
import 'package:aid_presenter/shared/protocols/transport_contract.dart'
    as proto;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_spacing.dart';

/// POC do HOST sobre Bluetooth Classic: envia comandos por RFCOMM.
class BluetoothHostPage extends ConsumerStatefulWidget {
  const BluetoothHostPage({super.key});

  @override
  ConsumerState<BluetoothHostPage> createState() => _BluetoothHostPageState();
}

class _BluetoothHostPageState extends ConsumerState<BluetoothHostPage> {
  final _indexController = TextEditingController(text: '0');
  int _sequence = 0;
  String _lastCommand = 'Nenhum';
  String _transferStatus = '';
  bool _transferring = false;
  Timer? _heartbeat;
  String? _previewPath;
  int _previewPage = 1;
  bool _previewIsPdf = true;
  String? _presentationId;
  PresentationSessionRecorder? _recorder;
  int _index = 0;
  int _totalSlides = 0;

  @override
  void initState() {
    super.initState();
    _recorder = PresentationSessionRecorder(
      ref.read(presentationHistoryRepositoryProvider),
    );
    _heartbeat = Timer.periodic(const Duration(seconds: 10), (_) {
      unawaited(_send(PresentationEvent.heartbeat, silent: true));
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
    _heartbeat?.cancel();
    _indexController.dispose();
    super.dispose();
  }

  int _clampIndex(int value) {
    if (value < 0) return 0;
    if (_totalSlides > 0) return value.clamp(0, _totalSlides - 1);
    return value;
  }

  Future<void> _send(
    PresentationEvent type, {
    int? index,
    bool silent = false,
  }) {
    switch (type) {
      case PresentationEvent.slideNext:
        _index = _clampIndex(_index + 1);
      case PresentationEvent.slidePrevious:
        _index = _clampIndex(_index - 1);
      case PresentationEvent.slideGoto:
        _index = _clampIndex(index ?? _index);
      default:
        break;
    }
    if (type == PresentationEvent.slideNext ||
        type == PresentationEvent.slidePrevious ||
        type == PresentationEvent.slideGoto) {
      unawaited(_recorder?.updateSlide(_index));
    }
    return _sendPayload(
      type,
      index == null ? const {} : {'index': index},
      silent: silent,
    );
  }

  Future<void> _sendPayload(
    PresentationEvent type,
    Map<String, dynamic> payload, {
    bool silent = false,
  }) async {
    final message = PresentationMessage(
      version: PresentationMessage.currentVersion,
      type: type,
      sessionId: 'bluetooth-local',
      deviceId: 'HOST',
      sessionToken: 'bluetooth-token',
      sequence: ++_sequence,
      timestamp: DateTime.now().millisecondsSinceEpoch,
      payload: payload,
    );
    await ref.read(bluetoothTransportProvider).send(message);
    if (mounted && !silent) setState(() => _lastCommand = type.wireName);
  }

  /// Envia a apresentação e seus arquivos em blocos pelo próprio Bluetooth.
  Future<void> _startPresentation() async {
    setState(() => _transferring = true);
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

      await _sendPayload(
        PresentationEvent.presentationChanged,
        descriptor.toJson(),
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
          await _sendPayload(PresentationEvent.transferProgress, {
            'assetId': slideAsset.assetId,
            'chunkIndex': i,
            'totalChunks': chunks.length,
            'data': chunks[i],
          }, silent: true);
        }
        await _sendPayload(PresentationEvent.transferComplete, {
          'assetId': slideAsset.assetId,
          'name': slideAsset.name,
          'type': slideAsset.type,
          'checksum': slideAsset.checksum,
          'pageCount': slideAsset.pageCount,
          'pageStart': slideAsset.pageStart,
          'pageEnd': slideAsset.pageEnd,
        }, silent: true);
      }
      _totalSlides = descriptor.totalSlides;
      await _send(PresentationEvent.slideGoto, index: descriptor.initialIndex);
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
    final transport = ref.watch(bluetoothTransportProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Bluetooth HOST')),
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
                    leading: const Icon(Icons.bluetooth),
                    title: Text('Estado: ${snapshot.data!.name}'),
                    subtitle: const Text('RFCOMM / SPP — comandos e metadados'),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              FilledButton(
                onPressed: () => transport.startServer(),
                child: const Text('Iniciar servidor'),
              ),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton(
                onPressed: _transferring ? null : _startPresentation,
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
                      _sendPayload(
                        PresentationEvent.inkStroke,
                        stroke.toPayload(),
                        silent: true,
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _send(PresentationEvent.slidePrevious),
                      child: const Text('Anterior'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => _send(PresentationEvent.slideNext),
                      child: const Text('Próximo'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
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
                onPressed: () => _send(
                  PresentationEvent.slideGoto,
                  index: int.tryParse(_indexController.text) ?? 0,
                ),
                child: const Text('Ir para slide'),
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Último comando: $_lastCommand'),
            ],
          ),
        ),
      ),
    );
  }
}
