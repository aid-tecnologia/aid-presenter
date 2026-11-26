import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:aid_presenter/app/providers.dart';
import 'package:aid_presenter/domain/usecases/presentation_engine.dart';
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
  Timer? _timer;
  int _seconds = 0;

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _seconds++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _engine?.removeListener(_onEngineChanged);
    WakelockPlus.disable();
    super.dispose();
  }

  void _onEngineChanged() {
    if (mounted) setState(() {});
  }

  String get _clock {
    final minutes = (_seconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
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
    if (confirmed == true && mounted) context.go('/');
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
      _engine ??= loaded..addListener(_onEngineChanged);
      final engine = _engine!;
      final slide = engine.current;

      return Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Colors.black54,
          foregroundColor: Colors.white,
          title: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.go('/'),
              ),
              Expanded(
                child: Text(
                  engine.presentation.name,
                  style: const TextStyle(color: Colors.white),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '${engine.index + 1} / ${engine.total}  $_clock',
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'Ver slides',
              icon: const Icon(Icons.grid_view),
              onPressed: () => _showSlideGrid(engine),
            ),
            IconButton(
              tooltip: engine.paused ? 'Retomar' : 'Pausar',
              icon: Icon(engine.paused ? Icons.play_arrow : Icons.pause),
              onPressed: engine.togglePause,
            ),
            FilledButton(
              onPressed: engine.hasNext ? engine.next : null,
              child: const Text('Próximo'),
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
        ),
        body: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(child: _SlideContent(slide: slide)),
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

class _SlideContent extends StatelessWidget {
  const _SlideContent({required this.slide});

  final ResolvedSlide slide;

  @override
  Widget build(BuildContext context) {
    if (slide.asset.isPdf) {
      return FutureBuilder<Uint8List>(
        future: PdfPageRenderer.render(slide.asset.localPath, slide.pageNumber),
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
