import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:aid_presenter/app/providers.dart';
import 'package:aid_presenter/domain/entities/app_preferences.dart';
import 'package:aid_presenter/features/presentation/ink_canvas.dart';
import 'package:aid_presenter/features/presentation/ink_controller.dart';
import 'package:aid_presenter/infrastructure/storage/display_cache.dart';
import 'package:aid_presenter/infrastructure/transport/wifi/wifi_display_client.dart';
import 'package:aid_presenter/shared/models/ink_stroke.dart';
import 'package:aid_presenter/shared/models/presentation_descriptor.dart';
import 'package:aid_presenter/shared/protocols/display_transport_source.dart';
import 'package:aid_presenter/shared/protocols/presentation_message.dart';
import 'package:aid_presenter/shared/protocols/transport_contract.dart'
    as proto;
import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import 'display_slide_prefetch.dart';
import 'presentation_stage.dart';

/// Única tela de DISPLAY, compartilhada por Wi-Fi, Bluetooth e Relay.
///
/// O transporte ativo é escolhido pela tela de configuração; aqui a origem
/// do conteúdo é irrelevante: mensagens chegam pelo mesmo protocolo v1 e os
/// arquivos já estão no `DisplayCache` (ou podem ser baixados pelo Wi-Fi).
class DisplaySessionPage extends ConsumerStatefulWidget {
  const DisplaySessionPage({super.key, this.cache});

  /// Permite isolar o cache em testes; em produção usa o diretório padrão.
  final DisplayCache? cache;

  @override
  ConsumerState<DisplaySessionPage> createState() => _DisplaySessionPageState();
}

class _DisplaySessionPageState extends ConsumerState<DisplaySessionPage> {
  late final DisplayCache _cache = widget.cache ?? DisplayCache();
  final InkController _ink = InkController();
  final Map<String, Map<int, String>> _chunks = {};
  final Set<String> _prefetching = {};

  PresentationDescriptor? _descriptor;
  int _index = 0;
  File? _currentFile;
  int _currentPage = 1;
  bool _isPdf = true;
  bool _paused = false;
  bool _ended = false;
  String? _error;
  String _status = '';
  double? _transferProgress;

  StreamSubscription<PresentationMessage>? _subscription;
  StreamSubscription<proto.ConnectionState>? _stateSubscription;
  DisplayTransportSource? _source;

  @override
  void dispose() {
    _subscription?.cancel();
    _stateSubscription?.cancel();
    _ink.dispose();
    super.dispose();
  }

  void _bind(DisplayTransportSource source) {
    if (_source == source) return;
    _subscription?.cancel();
    _stateSubscription?.cancel();
    _source = source;
    _subscription = source.messages.listen(
      (message) => unawaited(_onMessage(message)),
    );
    _stateSubscription = source.connectionState.listen((state) {
      if (!mounted) return;
      setState(() {
        if (state == proto.ConnectionState.disconnected) {
          _error = 'Conexão com o HOST perdida';
        } else if (state == proto.ConnectionState.connected) {
          _error = null;
        }
      });
    });
  }

  Future<void> _onMessage(PresentationMessage message) async {
    if (_error != null) setState(() => _error = null);
    setState(() => _status = message.type.wireName);
    switch (message.type) {
      case PresentationEvent.presentationChanged:
        final json = Map<String, dynamic>.from(message.payload as Map);
        final descriptor = PresentationDescriptor.fromJson(json);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(
          'last_presentation_descriptor',
          jsonEncode(descriptor.toJson()),
        );
        _chunks.clear();
        setState(() {
          _descriptor = descriptor;
          _index = descriptor.initialIndex;
          _ended = false;
        });
        await _loadSlide();
      case PresentationEvent.slideNext:
        await _changeIndex(1);
      case PresentationEvent.slidePrevious:
        await _changeIndex(-1);
      case PresentationEvent.slideGoto:
      case PresentationEvent.syncState:
        final target = message.payload['index'];
        if (target is int) await _goTo(target);
      case PresentationEvent.inkStroke:
        _ink.apply(
          InkStroke.fromPayload(Map<String, dynamic>.from(message.payload)),
        );
      case PresentationEvent.transferProgress:
        _handleChunk(message);
      case PresentationEvent.transferComplete:
        await _finishTransfer(message);
      case PresentationEvent.presentationPaused:
        setState(() => _paused = true);
      case PresentationEvent.presentationResumed:
        setState(() => _paused = false);
      case PresentationEvent.sessionEnded:
        setState(() => _ended = true);
      case PresentationEvent.error:
        setState(() => _error = message.payload['code']?.toString());
      default:
        break;
    }
  }

  void _handleChunk(PresentationMessage message) {
    final assetId = message.payload['assetId'] as String?;
    final chunkIndex = message.payload['chunkIndex'] as int?;
    final totalChunks = message.payload['totalChunks'] as int?;
    final data = message.payload['data'] as String?;
    if (assetId == null || chunkIndex == null || data == null) return;
    _chunks.putIfAbsent(assetId, () => {})[chunkIndex] = data;
    if (totalChunks != null && totalChunks > 0 && mounted) {
      setState(
        () => _transferProgress = ((chunkIndex + 1) / totalChunks).clamp(
          0.0,
          1.0,
        ),
      );
    }
  }

  Future<void> _finishTransfer(PresentationMessage message) async {
    final assetId = message.payload['assetId'] as String?;
    final checksum = message.payload['checksum'] as String?;
    final type = message.payload['type'] as String? ?? 'image';
    if (assetId == null || checksum == null) return;
    final chunks = _chunks.remove(assetId);
    if (chunks == null) return;

    final bytes = <int>[];
    for (final index in chunks.keys.toList()..sort()) {
      bytes.addAll(base64Decode(chunks[index]!));
    }
    if (sha256.convert(bytes).toString() != checksum) {
      setState(() => _error = 'Checksum inválido: $assetId');
      return;
    }
    await _cache.put(
      assetId,
      bytes,
      extension: type == 'pdf' ? '.pdf' : '.img',
    );
    if (mounted) setState(() => _transferProgress = null);
    await _loadSlide();
  }

  Future<void> _changeIndex(int delta) async {
    final descriptor = _descriptor;
    if (descriptor == null) return;
    final target = (_index + delta).clamp(0, descriptor.totalSlides - 1);
    await _goTo(target);
  }

  Future<void> _goTo(int index) async {
    final descriptor = _descriptor;
    if (descriptor == null || index == _index) return;
    setState(() => _index = index);
    await _loadSlide();
  }

  Future<void> _loadSlide() async {
    final descriptor = _descriptor;
    if (descriptor == null) return;
    try {
      final resolved = descriptor.resolve(_index);
      final extension = resolved.asset.isPdf ? '.pdf' : '.img';
      var file = await _cache.get(resolved.asset.assetId, extension: extension);

      // Somente o Wi-Fi pode baixar do HOST; Bluetooth/Relay já receberam os bytes.
      final source = ref.read(activeDisplayTransportProvider);
      if (file == null && source is WifiDisplayClient) {
        if (mounted) setState(() => _transferProgress = 0);
        file = await source.download(
          resolved.asset,
          onProgress: (progress) {
            if (mounted) setState(() => _transferProgress = progress);
          },
        );
      }
      if (!mounted) return;
      setState(() {
        _currentFile = file;
        _currentPage = resolved.pageNumber;
        _isPdf = resolved.asset.isPdf;
        _error = null;
        _transferProgress = null;
      });
      unawaited(_prefetchNextSlide(descriptor, _index));
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = error.toString();
          _transferProgress = null;
        });
      }
    }
  }

  /// Evita downloads concorrentes do mesmo próximo arquivo.
  Future<void> _prefetchNextSlide(
    PresentationDescriptor descriptor,
    int currentIndex,
  ) async {
    final nextIndex = currentIndex + 1;
    if (nextIndex >= descriptor.totalSlides) return;

    final resolved = descriptor.resolve(nextIndex);
    final extension = resolved.asset.isPdf ? '.pdf' : '.img';
    final key = '${resolved.asset.assetId}|$extension';
    if (!_prefetching.add(key)) return;

    try {
      if (!mounted) return;
      await prefetchNextDisplaySlide(
        descriptor: descriptor,
        currentIndex: currentIndex,
        cache: _cache,
        source: ref.read(activeDisplayTransportProvider),
      );
    } finally {
      _prefetching.remove(key);
    }
  }

  Future<void> _loadSavedDescriptor() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('last_presentation_descriptor');
    if (raw == null || !mounted) return;
    try {
      final descriptor = PresentationDescriptor.fromJson(
        Map<String, dynamic>.from(jsonDecode(raw) as Map),
      );
      setState(() => _descriptor ??= descriptor);
      await _loadSlide();
    } on Object {
      // Descriptor corrompido é ignorado.
    }
  }

  @override
  Widget build(BuildContext context) {
    final source = ref.watch(activeDisplayTransportProvider);
    if (source != null) _bind(source);

    return Scaffold(body: SafeArea(child: _buildBody()));
  }

  @override
  void initState() {
    super.initState();
    unawaited(_loadSavedDescriptor());
  }

  Widget _buildBody() {
    if (_ended) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Apresentação encerrada',
              style: TextStyle(fontSize: 24),
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              onPressed: () => context.go('/'),
              child: const Text('Voltar ao início'),
            ),
          ],
        ),
      );
    }

    final descriptor = _descriptor;
    if (descriptor == null) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.desktop_windows_outlined, size: 56),
            SizedBox(height: AppSpacing.md),
            Text('Aguardando apresentação', style: TextStyle(fontSize: 24)),
            Text('Inicie uma apresentação no celular.'),
          ],
        ),
      );
    }

    return PresentationStage(
      file: _currentFile,
      isPdf: _isPdf,
      pageNumber: _currentPage,
      name: descriptor.name,
      index: _index,
      total: descriptor.totalSlides,
      paused: _paused,
      error: _error,
      status: _status.isEmpty ? null : _status,
      transferProgress: _transferProgress,
      renderWidth:
          ref.watch(appPreferencesProvider).value?.renderQuality.width ??
          RenderQuality.high.width,
      inkOverlay: InkCanvas(controller: _ink, interactive: false),
    );
  }
}
