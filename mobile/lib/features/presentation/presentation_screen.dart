import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:aid_presenter/app/providers.dart';
import 'package:aid_presenter/domain/entities/app_preferences.dart';
import 'package:aid_presenter/domain/repositories/presentation_history_repository.dart';
import 'package:aid_presenter/domain/usecases/presentation_engine.dart';
import 'package:aid_presenter/features/presentation/presentation_timer_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../infrastructure/media/pdf_page_renderer.dart';

import '../../core/theme/app_spacing.dart';

/// Execução da apresentação no próprio dispositivo, sem depender de conexão.
class PresentationScreen extends ConsumerStatefulWidget {
  const PresentationScreen({required this.presentationId, super.key});

  final String presentationId;

  @override
  ConsumerState<PresentationScreen> createState() => _PresentationScreenState();
}

class _PresentationScreenState extends ConsumerState<PresentationScreen> {
  PresentationEngine? _engine;
  String? _currentNote;
  bool _hasNotes = false;
  PresentationHistoryRepository? _historyRepository;
  String? _sessionId;
  int _lastSessionIndex = 0;
  bool _startingSession = false;

  @override
  void initState() {
    super.initState();
    _historyRepository = ref.read(presentationHistoryRepositoryProvider);
    unawaited(_applyWakelock());
  }

  Future<void> _applyWakelock() async {
    final prefs = await ref.read(appPreferencesProvider.future);
    if (!mounted || !prefs.keepScreenOn) return;
    await WakelockPlus.enable();
  }

  @override
  void dispose() {
    _finishSession();
    _engine?.removeListener(_onEngineChanged);
    WakelockPlus.disable();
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
      // O histórico não pode impedir a apresentação de abrir.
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
    unawaited(_loadCurrentNote());
  }

  Future<void> _loadCurrentNote() async {
    final engine = _engine;
    if (engine == null) return;
    final repository = await ref.read(presenterNotesRepositoryProvider.future);
    final note = await repository.get(widget.presentationId, engine.index);
    if (!mounted || _engine != engine) return;
    setState(() {
      _currentNote = note;
      _hasNotes = note != null && note.trim().isNotEmpty;
    });
  }

  Future<void> _showNotes(PresentationEngine engine) async {
    final repository = await ref.read(presenterNotesRepositoryProvider.future);
    final initial =
        await repository.get(widget.presentationId, engine.index) ?? '';
    if (!mounted) return;
    final controller = TextEditingController(text: initial);
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => PopScope(
        canPop: false,
        child: AlertDialog(
          title: Text('Anotações do slide ${engine.index + 1}'),
          content: SizedBox(
            width: double.maxFinite,
            child: TextField(
              controller: controller,
              maxLines: 5,
              decoration: const InputDecoration(
                hintText: 'Escreva suas anotações para este slide…',
                border: OutlineInputBorder(),
              ),
              onChanged: (text) => unawaited(
                repository.set(widget.presentationId, engine.index, text),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                controller.clear();
                unawaited(
                  repository.set(widget.presentationId, engine.index, ''),
                );
              },
              child: const Text('Limpar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Concluir'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    await _loadCurrentNote();
  }

  Future<void> _confirmEnd() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Encerrar apresentação?'),
        content: const Text('Você poderá retomar depois pelo mesmo slide.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Continuar apresentando'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Encerrar apresentação'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      _finishSession();
      context.go('/');
    }
  }

  void _showSlideGrid(PresentationEngine engine) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              Text(
                'Slides da apresentação',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: AppSpacing.sm,
                    crossAxisSpacing: AppSpacing.sm,
                  ),
                  itemCount: engine.total,
                  itemBuilder: (context, index) {
                    final slide = engine.resolve(engine.slides[index]);
                    return OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        backgroundColor: index == engine.index
                            ? Theme.of(context).colorScheme.primaryContainer
                            : null,
                      ),
                      onPressed: () {
                        engine.goto(index);
                        Navigator.pop(context);
                      },
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('${index + 1}'),
                          Text(
                            slide.asset.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(presentationEngineProvider(widget.presentationId));

    if (async.hasValue) {
      final loaded = async.requireValue;
      if (_engine == null) {
        _engine = loaded..addListener(_onEngineChanged);
        unawaited(_loadCurrentNote());
        unawaited(_startSession(loaded));
      }
      final engine = _engine!;
      final slide = engine.current;

      return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.black54,
          foregroundColor: Colors.white,
          title: Semantics(
            label:
                'Slide ${engine.index + 1} de ${engine.total}, '
                '${engine.presentation.name}',
            excludeSemantics: true,
            child: Text(
              '${engine.index + 1}/${engine.total}  ·  '
              '${engine.presentation.name}',
              style: const TextStyle(color: Colors.white, fontSize: 18),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          actions: [
            IconButton(
              tooltip: 'Anterior',
              icon: const Icon(Icons.skip_previous),
              onPressed: engine.hasPrevious ? engine.previous : null,
            ),
            IconButton(
              tooltip: 'Ver slides',
              icon: const Icon(Icons.grid_view),
              onPressed: () => _showSlideGrid(engine),
            ),
            IconButton(
              tooltip: 'Anotações',
              icon: Icon(_hasNotes ? Icons.notes : Icons.note_add),
              onPressed: () => _showNotes(engine),
            ),
            IconButton(
              tooltip: engine.paused ? 'Retomar' : 'Pausar',
              icon: Icon(engine.paused ? Icons.play_arrow : Icons.pause),
              onPressed: engine.togglePause,
            ),
            IconButton(
              tooltip: 'Próximo',
              icon: const Icon(Icons.skip_next),
              onPressed: engine.hasNext ? engine.next : null,
            ),
          ],
        ),
        body: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(child: _SlideContent(slide: slide)),
            Positioned(
              top: AppSpacing.sm,
              left: AppSpacing.sm,
              right: AppSpacing.sm,
              child: Align(
                alignment: Alignment.topLeft,
                child: PresentationTimerBar(
                  presentationId: widget.presentationId,
                  slideIndex: engine.index,
                  paused: engine.paused,
                ),
              ),
            ),
            if (_currentNote != null && _currentNote!.trim().isNotEmpty)
              Positioned(
                left: AppSpacing.lg,
                right: AppSpacing.lg,
                bottom: AppSpacing.lg,
                child: Card(
                  color: Colors.black87,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Text(
                      _currentNote!,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ),
            if (engine.paused)
              Center(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Apresentação pausada',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        FilledButton(
                          onPressed: engine.togglePause,
                          child: const Text('Retomar apresentação'),
                        ),
                        TextButton(
                          onPressed: _confirmEnd,
                          child: const Text('Encerrar apresentação'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    }

    return Scaffold(
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Erro: $error')),
        data: (_) => const SizedBox.shrink(),
      ),
    );
  }
}

class _SlideContent extends ConsumerWidget {
  const _SlideContent({required this.slide});

  final ResolvedSlide slide;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final renderWidth =
        ref.watch(appPreferencesProvider).value?.renderQuality.width ??
        RenderQuality.high.width;
    if (slide.asset.isPdf) {
      return FutureBuilder<Uint8List>(
        future: PdfPageRenderer.render(
          slide.asset.localPath,
          slide.pageNumber,
          width: renderWidth,
        ),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return InteractiveViewer(
            child: Center(
              child: FittedBox(child: Image.memory(snapshot.data!)),
            ),
          );
        },
      );
    }

    return InteractiveViewer(
      child: Center(
        child: FittedBox(child: Image.file(File(slide.asset.localPath))),
      ),
    );
  }
}
