import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:aid_presenter/app/providers.dart';
import 'package:crypto/crypto.dart';
import 'package:aid_presenter/infrastructure/media/pdf_page_renderer.dart';
import 'package:aid_presenter/infrastructure/storage/display_cache.dart';
import 'package:aid_presenter/infrastructure/transport/bluetooth/bluetooth_transport.dart';
import 'package:aid_presenter/shared/models/presentation_descriptor.dart';
import 'package:aid_presenter/shared/protocols/presentation_message.dart';
import 'package:aid_presenter/shared/protocols/transport_contract.dart'
    as proto;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/app_spacing.dart';
import 'presentation_stage.dart';

/// POC do DISPLAY sobre Bluetooth: comandos por RFCOMM e slides do cache local.
class BluetoothDisplayPage extends ConsumerStatefulWidget {
  const BluetoothDisplayPage({super.key});

  @override
  ConsumerState<BluetoothDisplayPage> createState() =>
      _BluetoothDisplayPageState();
}

class _BluetoothDisplayPageState extends ConsumerState<BluetoothDisplayPage> {
  StreamSubscription<PresentationMessage>? _subscription;
  final _cache = DisplayCache();
  List<BluetoothDeviceInfo> _devices = [];
  PresentationDescriptor? _descriptor;
  File? _currentFile;
  int _currentPage = 1;
  bool _isPdf = true;
  bool _presentationMode = false;
  int _index = 0;
  String _last = 'Nenhum';
  String _transferStatus = '';
  final Map<String, Map<int, String>> _chunks = {};
  String? _error;
  String? _lastAddress;
  Timer? _reconnectTimer;
  int _attempts = 0;

  @override
  void initState() {
    super.initState();
    _subscription = ref.read(bluetoothTransportProvider).messages.listen((
      message,
    ) {
      if (!mounted) return;
      setState(() => _last = message.type.wireName);
      switch (message.type) {
        case PresentationEvent.slideNext:
          setState(() => _index++);
          unawaited(_updateSlide());
        case PresentationEvent.slidePrevious:
          setState(() {
            if (_index > 0) _index--;
          });
          unawaited(_updateSlide());
        case PresentationEvent.slideGoto:
          final target = message.payload['index'];
          if (target is int) {
            setState(() => _index = target);
            unawaited(_updateSlide());
          }
        case PresentationEvent.presentationChanged:
          unawaited(_handlePresentationChanged(message));
        case PresentationEvent.transferProgress:
          _handleChunk(message);
        case PresentationEvent.transferComplete:
          unawaited(_finishTransfer(message));
        default:
          break;
      }
    });
    _loadDescriptor();
    _loadDevices();
  }

  Future<void> _handlePresentationChanged(PresentationMessage message) async {
    final json = Map<String, dynamic>.from(message.payload as Map);
    final descriptor = PresentationDescriptor.fromJson(json);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'last_presentation_descriptor',
      jsonEncode(descriptor.toJson()),
    );
    _chunks.clear();
    if (!mounted) return;
    setState(() {
      _descriptor = descriptor;
      _index = descriptor.initialIndex;
      _transferStatus = 'Recebendo arquivos…';
      _presentationMode = true;
    });
    unawaited(_updateSlide());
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
    unawaited(_updateSlide());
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
      _currentPage = resolved.pageNumber;
      _isPdf = resolved.asset.isPdf;
      if (file == null) {
        _error = 'Conteúdo não está no cache. Transfira a apresentação por Wi-Fi antes.';
      }
    });
  }

  Future<void> _loadDevices() async {
    final transport = ref.read(bluetoothTransportProvider);
    if (!await transport.isEnabled()) {
      if (mounted) {
        setState(() => _error = 'Bluetooth desativado neste dispositivo.');
      }
      return;
    }
    final devices = await transport.bondedDevices();
    if (mounted) setState(() => _devices = devices);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _reconnectTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final transport = ref.watch(bluetoothTransportProvider);

    if (_presentationMode && _descriptor != null) {
      return Scaffold(
        body: SafeArea(
          child: PresentationStage(
            file: _currentFile,
            isPdf: _isPdf,
            pageNumber: _currentPage,
            name: _descriptor!.name,
            index: _index,
            total: _descriptor!.totalSlides,
            error: _error,
            status: 'Bluetooth · $_last',
            onBack: () => setState(() => _presentationMode = false),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Bluetooth DISPLAY')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: StreamBuilder<proto.ConnectionState>(
                stream: transport.connectionState,
                initialData: transport.lastConnectionState,
                builder: (context, snapshot) {
                  final state = snapshot.data!;
                  if (state == proto.ConnectionState.connected) {
                    _attempts = 0;
                  } else if (_lastAddress != null &&
                      _attempts < 10 &&
                      _reconnectTimer == null) {
                    _attempts++;
                    _reconnectTimer = Timer(const Duration(seconds: 3), () {
                      _reconnectTimer = null;
                      ref
                          .read(bluetoothTransportProvider)
                          .connectToAddress(_lastAddress!);
                    });
                  }
                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.bluetooth),
                      title: Text('Slide $_index'),
                      subtitle: Text('Estado: ${state.name} · $_last'),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Dispositivos pareados',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (_devices.isEmpty)
                    const Text('Nenhum dispositivo pareado encontrado.')
                  else
                    Wrap(
                      spacing: AppSpacing.sm,
                      children: [
                        for (final device in _devices)
                          OutlinedButton.icon(
                            icon: const Icon(Icons.bluetooth),
                            label: Text(device.name),
                            onPressed: () {
                              _lastAddress = device.address;
                              _attempts = 0;
                              transport.connectToAddress(device.address);
                            },
                          ),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: _currentFile == null
                  ? const Center(child: Text('Aguardando conteúdo em cache…'))
                  : _isPdf
                  ? FutureBuilder<Uint8List>(
                      future: PdfPageRenderer.render(
                        _currentFile!.path,
                        _currentPage,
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
            if (_transferStatus.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Text(_transferStatus),
              ),
            if (_descriptor != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Exibir apresentação'),
                  onPressed: () => setState(() => _presentationMode = true),
                ),
              ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
