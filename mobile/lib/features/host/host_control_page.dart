import 'dart:async';

import 'package:aid_presenter/app/providers.dart';
import 'package:aid_presenter/domain/usecases/presentation_session_recorder.dart';
import 'package:aid_presenter/features/presentation/host_ink_preview.dart';
import 'package:aid_presenter/infrastructure/transport/wifi/wifi_host_session.dart';
import 'package:aid_presenter/features/presentation/presentation_timer_bar.dart';
import 'package:aid_presenter/domain/usecases/presentation_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';

/// HOST: controla a apresentação e envia comandos ao DISPLAY.
class HostControlPage extends ConsumerStatefulWidget {
  const HostControlPage({required this.presentationId, super.key});

  final String presentationId;

  @override
  ConsumerState<HostControlPage> createState() => _HostControlPageState();
}

class _HostControlPageState extends ConsumerState<HostControlPage> {
  PresentationEngine? _engine;
  PresentationSessionRecorder? _recorder;
  StreamSubscription<TransferProgress>? _transferSubscription;
  TransferProgress? _transfer;

  @override
  void initState() {
    super.initState();
    _recorder = PresentationSessionRecorder(
      ref.read(presentationHistoryRepositoryProvider),
    );
    _transferSubscription = ref
        .read(hostSessionProvider)
        .transferProgress
        .listen((progress) {
          if (!mounted) return;
          setState(() => _transfer = progress.isComplete ? null : progress);
        });
  }

  @override
  void dispose() {
    unawaited(_transferSubscription?.cancel());
    unawaited(_recorder?.finish(lastSlideIndex: _engine?.index));
    _engine?.removeListener(_onEngineChanged);
    super.dispose();
  }

  void _onEngineChanged() {
    if (mounted) setState(() {});
    final engine = _engine;
    if (engine != null) {
      unawaited(_recorder?.updateSlide(engine.index));
    }
  }

  void _navigate(void Function() action) {
    action();
    final engine = _engine;
    if (engine != null) {
      ref.read(hostSessionProvider).goto(engine.index);
    }
  }

  void _togglePause() {
    final engine = _engine;
    if (engine == null) return;
    engine.togglePause();
    final session = ref.read(hostSessionProvider);
    if (engine.paused) {
      session.pause();
    } else {
      session.resume();
    }
  }

  void _showGrid(PresentationEngine engine) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: GridView.builder(
          padding: const EdgeInsets.all(AppSpacing.lg),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisSpacing: AppSpacing.sm,
            crossAxisSpacing: AppSpacing.sm,
          ),
          itemCount: engine.total,
          itemBuilder: (context, index) => OutlinedButton(
            onPressed: () {
              _navigate(() => engine.goto(index));
              Navigator.pop(context);
            },
            child: Text('${index + 1}'),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(presentationEngineProvider(widget.presentationId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Controle da apresentação'),
        actions: [
          TextButton(
            onPressed: () {
              unawaited(_recorder?.finish(lastSlideIndex: _engine?.index));
              ref.read(hostSessionProvider).end();
              context.go('/');
            },
            child: const Text('Encerrar'),
          ),
        ],
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Erro: $error')),
        data: (loaded) {
          _engine ??= loaded..addListener(_onEngineChanged);
          final recorder = _recorder;
          if (recorder != null && !recorder.isRecording) {
            unawaited(
              recorder.start(
                presentationId: loaded.presentation.id,
                presentationName: loaded.presentation.name,
                totalSlides: loaded.total,
                initialIndex: loaded.index,
              ),
            );
          }
          final engine = _engine!;
          final slide = engine.current;

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        children: [
                          Text(
                            '${engine.index + 1} / ${engine.total}',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(slide.asset.name),
                          Text(
                            'Página ${slide.pageNumber} de ${slide.asset.pageCount}',
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_transfer != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    _TransferBar(
                      progress: _transfer!,
                      name: _engine?.assets[_transfer!.assetId]?.name,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: PresentationTimerBar(
                      presentationId: widget.presentationId,
                      slideIndex: engine.index,
                      paused: engine.paused,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  HostInkPreview(
                    assetPath: slide.asset.localPath,
                    pageNumber: slide.pageNumber,
                    isPdf: slide.asset.isPdf,
                    onStroke: (stroke) => unawaited(
                      ref.read(hostSessionProvider).sendInk(stroke),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: engine.hasPrevious
                              ? () => _navigate(engine.previous)
                              : null,
                          child: const Text('Anterior'),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: FilledButton(
                          onPressed: engine.hasNext
                              ? () => _navigate(engine.next)
                              : null,
                          child: const Text('Próximo'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  OutlinedButton(
                    onPressed: () => _showGrid(engine),
                    child: const Text('Ver slides'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  OutlinedButton(
                    onPressed: _togglePause,
                    child: Text(engine.paused ? 'Retomar' : 'Pausar'),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Comandos enviados ao tablet pela rede local.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Indicador de envio de arquivo do HOST para os displays.
class _TransferBar extends StatelessWidget {
  const _TransferBar({required this.progress, this.name});

  final TransferProgress progress;
  final String? name;

  @override
  Widget build(BuildContext context) {
    final percent = (progress.fraction * 100).round();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              name == null
                  ? 'Enviando para os displays… $percent%'
                  : 'Enviando $name… $percent%',
            ),
            const SizedBox(height: AppSpacing.sm),
            Semantics(
              liveRegion: true,
              label: 'Transferência $percent por cento',
              excludeSemantics: true,
              child: LinearProgressIndicator(value: progress.fraction),
            ),
          ],
        ),
      ),
    );
  }
}
