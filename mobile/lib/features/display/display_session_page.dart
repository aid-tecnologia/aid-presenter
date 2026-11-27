import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:aid_presenter/app/providers.dart';
import 'package:aid_presenter/infrastructure/media/pdf_page_renderer.dart';
import 'package:aid_presenter/shared/models/presentation_descriptor.dart';
import 'package:aid_presenter/shared/protocols/presentation_message.dart';
import 'package:aid_presenter/shared/protocols/transport_contract.dart'
    as proto;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';

/// DISPLAY: aguarda o HOST e exibe os slides recebidos em tela cheia.
class DisplaySessionPage extends ConsumerStatefulWidget {
  const DisplaySessionPage({super.key});

  @override
  ConsumerState<DisplaySessionPage> createState() => _DisplaySessionPageState();
}

class _DisplaySessionPageState extends ConsumerState<DisplaySessionPage> {
  PresentationDescriptor? _descriptor;
  int _index = 0;
  File? _currentFile;
  int _currentPage = 1;
  bool _isPdf = true;
  bool _paused = false;
  bool _ended = false;
  bool _loading = false;
  String? _error;

  StreamSubscription<PresentationMessage>? _subscription;
  StreamSubscription<proto.ConnectionState>? _stateSubscription;

  @override
  void dispose() {
    _subscription?.cancel();
    _stateSubscription?.cancel();
    super.dispose();
  }

  Future<void> _onMessage(PresentationMessage message) async {
    if (_error != null) setState(() => _error = null);
    switch (message.type) {
      case PresentationEvent.presentationChanged:
        final json = Map<String, dynamic>.from(message.payload as Map);
        final descriptor = PresentationDescriptor.fromJson(json);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(
          'last_presentation_descriptor',
          jsonEncode(descriptor.toJson()),
        );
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
    setState(() => _loading = true);
    try {
      final resolved = descriptor.resolve(_index);
      final file = await ref
          .read(displayClientProvider)
          .download(resolved.asset);
      if (mounted) {
        setState(() {
          _currentFile = file;
          _currentPage = resolved.pageNumber;
          _isPdf = resolved.asset.isPdf;
          _error = null;
          _loading = false;
        });
      }
      // Pré-carrega o próximo slide sem bloquear a interface.
      if (_index + 1 < descriptor.totalSlides) {
        final next = descriptor.resolve(_index + 1);
        unawaited(
          ref
              .read(displayClientProvider)
              .download(next.asset)
              .catchError((_) => File('')),
        );
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = error.toString();
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final client = ref.watch(displayClientProvider);
    _subscription ??= client.messages.listen(
      (message) => unawaited(_onMessage(message)),
    );
    _stateSubscription ??= client.connectionState.listen((state) {
      if (!mounted) return;
      if (state == proto.ConnectionState.disconnected) {
        setState(() => _error = 'Conexão com o HOST perdida');
      } else if (state == proto.ConnectionState.connected) {
        setState(() => _error = null);
      }
    });

    return Scaffold(body: SafeArea(child: _buildBody()));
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

    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(child: _buildSlide()),
        _buildHeader(descriptor),
        if (_paused)
          const Center(
            child: Card(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.xl),
                child: Text(
                  'Apresentação pausada',
                  style: TextStyle(fontSize: 22),
                ),
              ),
            ),
          ),
        if (_error != null)
          Positioned(
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            bottom: AppSpacing.lg,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Text(_error!),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSlide() {
    if (_loading || _currentFile == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (!_isPdf) {
      return FittedBox(child: Image.file(_currentFile!));
    }
    return FutureBuilder<Uint8List>(
      future: PdfPageRenderer.render(_currentFile!.path, _currentPage),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        return FittedBox(child: Image.memory(snapshot.data!));
      },
    );
  }

  Widget _buildHeader(PresentationDescriptor descriptor) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        color: const Color(0x88000000),
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Row(
          children: [
            const Icon(Icons.desktop_windows, color: Colors.white),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                descriptor.name,
                style: const TextStyle(color: Colors.white),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              '${_index + 1}/${descriptor.totalSlides}',
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
