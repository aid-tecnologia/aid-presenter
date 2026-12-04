import 'dart:async';

import 'package:aid_presenter/app/providers.dart';
import 'package:aid_presenter/domain/repositories/presentation_history_repository.dart';
import 'package:aid_presenter/features/presentation/host_ink_preview.dart';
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
  PresentationHistoryRepository? _historyRepository;
  String? _sessionId;
  int _lastSessionIndex = 0;
  bool _startingSession = false;

  @override
  void initState() {
    super.initState();
    _historyRepository = ref.read(presentationHistoryRepositoryProvider);
  }

  @override
  void dispose() {
    _finishSession();
    _engine?.removeListener(_onEngineChanged);
    super.dispose();
  }

  Future<void> _startSession(PresentationEngine engine) async {
    final repository = _historyRepository;
    if (repository == null || _sessionId != null || _startingSession) return;
    _startingSession = true;
    final initialIndex = engine.index;
    try {
      final id = await repository.startSession(
        presentationId: engine.presentation.id,
        presentationName: engine.presentation.name,
        totalSlides: engine.total,
        initialIndex: initialIndex,
      );
      _sessionId = id;
      _lastSessionIndex = initialIndex;
      if (engine.index != initialIndex) {
        _lastSessionIndex = engine.index;
        await repository.updateSlide(id, engine.index);
      }
    } on Object {
      // O histórico não pode impedir o controle de abrir.
    } finally {
      _startingSession = false;
    }
  }

  void _finishSession() {
    final repository = _historyRepository;
    final sessionId = _sessionId;
    if (repository == null || sessionId == null) return;
    _sessionId = null;
    unawaited(
      repository.finishSession(sessionId, lastSlideIndex: _engine?.index),
    );
  }

  void _onEngineChanged() {
    if (mounted) setState(() {});
    final engine = _engine;
    final repository = _historyRepository;
    final sessionId = _sessionId;
    if (engine != null &&
        repository != null &&
        sessionId != null &&
        engine.index != _lastSessionIndex) {
      _lastSessionIndex = engine.index;
      unawaited(repository.updateSlide(sessionId, engine.index));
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
              _finishSession();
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
          if (_sessionId == null && !_startingSession) {
            unawaited(_startSession(loaded));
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
