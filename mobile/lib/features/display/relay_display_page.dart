import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:aid_presenter/app/providers.dart';
import 'package:aid_presenter/infrastructure/transport/relay/fallback_policy.dart';
import 'package:crypto/crypto.dart';
import 'package:aid_presenter/infrastructure/media/pdf_page_renderer.dart';
import 'package:aid_presenter/infrastructure/storage/display_cache.dart';
import 'package:aid_presenter/shared/models/presentation_descriptor.dart';
import 'package:aid_presenter/shared/protocols/presentation_message.dart';
import 'package:aid_presenter/shared/protocols/transport_contract.dart'
    as proto;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/app_spacing.dart';
import 'presentation_stage.dart';

/// DISPLAY: informa o código da sala, autoriza e conecta ao Relay.
class RelayDisplayPage extends ConsumerStatefulWidget {
  const RelayDisplayPage({super.key});

  @override
  ConsumerState<RelayDisplayPage> createState() => _RelayDisplayPageState();
}

class _RelayDisplayPageState extends ConsumerState<RelayDisplayPage> {
  final _urlController = TextEditingController();
  final _codeController = TextEditingController();
  final _cache = DisplayCache();
  StreamSubscription<PresentationMessage>? _subscription;
  PresentationDescriptor? _descriptor;
  File? _currentFile;
  int _index = 0;
  int _pageNumber = 1;
  bool _isPdf = false;
  bool _presentationMode = false;
  String _last = 'Nenhuma';
  String _transferStatus = '';
  final Map<String, Map<int, String>> _chunks = {};
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _subscription = ref.read(relayTransportProvider).messages.listen((message) {
      if (!mounted) return;
      setState(() => _last = message.type.wireName);
      switch (message.type) {
        case PresentationEvent.slideNext:
          setState(() => _index++);
        case PresentationEvent.slidePrevious:
          setState(() {
            if (_index > 0) _index--;
          });
        case PresentationEvent.slideGoto:
        case PresentationEvent.syncState:
          final target = message.payload['index'];
          if (target is int) setState(() => _index = target);
        case PresentationEvent.presentationChanged:
          unawaited(_handlePresentationChanged(message));
        case PresentationEvent.transferProgress:
          _handleChunk(message);
        case PresentationEvent.transferComplete:
          unawaited(_finishTransfer(message));
        default:
          break;
      }
      unawaited(_updateSlide());
    });
    _loadDescriptor();
    SharedPreferences.getInstance().then((prefs) {
      final saved = prefs.getString('relay_base_url');
      final url = saved ?? ref.read(relayTransportProvider).baseUrl;
      if (mounted) setState(() => _urlController.text = url);
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _urlController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _loadDescriptor() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('last_presentation_descriptor');
    if (raw == null || !mounted) return;
    try {
      final descriptor = PresentationDescriptor.fromJson(
        Map<String, dynamic>.from(jsonDecode(raw) as Map),
      );
      setState(() => _descriptor = descriptor);
      await _updateSlide();
    } on Object {
      // Descriptor corrompido é ignorado.
    }
  }

  Future<void> _handlePresentationChanged(PresentationMessage message) async {
    final json = Map<String, dynamic>.from(message.payload as Map);
    final descriptor = PresentationDescriptor.fromJson(json);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'last_presentation_descriptor',
      jsonEncode(descriptor.toJson()),
    );
    if (!mounted) return;
    _chunks.clear();
    setState(() {
      _descriptor = descriptor;
      _index = descriptor.initialIndex;
      _transferStatus = 'Recebendo arquivos…';
      _presentationMode = true;
    });
  }

  void _handleChunk(PresentationMessage message) {
    final assetId = message.payload['assetId'] as String?;
    final chunkIndex = message.payload['chunkIndex'] as int?;
    final data = message.payload['data'] as String?;
    if (assetId == null || chunkIndex == null || data == null) return;
    final chunks = _chunks.putIfAbsent(assetId, () => {});
    chunks[chunkIndex] = data;
    if (mounted) {
      setState(() => _transferStatus = '$assetId: ${chunks.length} blocos');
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
    final actual = sha256.convert(bytes).toString();
    if (actual != checksum) {
      if (mounted) {
        setState(() => _transferStatus = 'Checksum inválido: $assetId');
      }
      return;
    }
    await _cache.put(
      assetId,
      bytes,
      extension: type == 'pdf' ? '.pdf' : '.img',
    );
    if (mounted) {
      setState(() => _transferStatus = '$assetId recebido e validado');
    }
    await _updateSlide();
  }

  Future<void> _updateSlide() async {
    final descriptor = _descriptor;
    if (descriptor == null || !mounted) return;
    final safeIndex = _index.clamp(0, descriptor.totalSlides - 1);
    final resolved = descriptor.resolve(safeIndex);
    final extension = resolved.asset.isPdf ? '.pdf' : '.img';
    final file = await _cache.get(resolved.asset.assetId, extension: extension);
    if (!mounted) return;
    setState(() {
      _currentFile = file;
      _pageNumber = resolved.pageNumber;
      _isPdf = resolved.asset.isPdf;
    });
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
    } on Object catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final transport = ref.watch(relayTransportProvider);

    if (_presentationMode && _descriptor != null) {
      return Scaffold(
        body: SafeArea(
          child: PresentationStage(
            file: _currentFile,
            isPdf: _isPdf,
            pageNumber: _pageNumber,
            name: _descriptor!.name,
            index: _index,
            total: _descriptor!.totalSlides,
            error: _error,
            status: 'Relay · $_last',
            onBack: () => setState(() => _presentationMode = false),
          ),
        ),
      );
    }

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
              const SizedBox(height: AppSpacing.lg),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.slideshow),
                  title: Text('Slide $_index'),
                  subtitle: Text('Última mensagem: $_last'),
                ),
              ),
              if (_transferStatus.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: Text(_transferStatus),
                ),
              if (_descriptor != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Exibir apresentação'),
                    onPressed: () => setState(() => _presentationMode = true),
                  ),
                ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                height: 360,
                child: _currentFile == null
                    ? const Center(
                        child: Text('Aguardando conteúdo em cache…'),
                      )
                    : _isPdf
                    ? FutureBuilder<Uint8List>(
                        future: PdfPageRenderer.render(
                          _currentFile!.path,
                          _pageNumber,
                        ),
                        builder: (context, snapshot) {
                          if (!snapshot.hasData) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }
                          return FittedBox(child: Image.memory(snapshot.data!));
                        },
                      )
                    : FittedBox(child: Image.file(_currentFile!)),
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
