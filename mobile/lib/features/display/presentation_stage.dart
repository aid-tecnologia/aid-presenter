import 'dart:io';
import 'dart:typed_data';

import 'package:aid_presenter/core/theme/app_spacing.dart';
import 'package:aid_presenter/infrastructure/media/pdf_page_renderer.dart';
import 'package:material_ui/material_ui.dart';

/// Superfície de apresentação compartilhada por todos os transportes.
///
/// Exibe o slide em tela cheia, com cabeçalho discreto e overlays de
/// pausa/erro/status. A origem do conteúdo (Wi-Fi, Bluetooth, Relay ou
/// cache local) é irrelevante para este widget.
class PresentationStage extends StatelessWidget {
  const PresentationStage({
    super.key,
    required this.file,
    required this.isPdf,
    required this.pageNumber,
    required this.name,
    required this.index,
    required this.total,
    this.paused = false,
    this.error,
    this.status,
    this.transferProgress,
    this.onBack,
    this.inkOverlay,
    this.renderWidth = 1400,
  });

  final File? file;
  final bool isPdf;
  final int pageNumber;
  final String name;
  final int index;
  final int total;
  final bool paused;
  final String? error;
  final String? status;
  final double? transferProgress;
  final VoidCallback? onBack;
  final Widget? inkOverlay;

  /// Largura usada para rasterizar páginas de PDF (qualidade de renderização).
  final int renderWidth;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: _Slide(
            file: file,
            isPdf: isPdf,
            page: pageNumber,
            transferProgress: transferProgress,
            renderWidth: renderWidth,
          ),
        ),
        if (inkOverlay != null) Positioned.fill(child: inkOverlay!),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Container(
            // Scrim opaco o bastante para manter o contraste do texto mesmo
            // sobre slides claros.
            color: const Color(0xCC000000),
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              children: [
                if (onBack != null)
                  IconButton(
                    tooltip: 'Controles',
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: onBack,
                  )
                else
                  const Icon(Icons.desktop_windows, color: Colors.white),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    name,
                    style: const TextStyle(color: Colors.white),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (status != null && status!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: Text(
                      status!,
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                Semantics(
                  label: 'Slide ${index + 1} de $total',
                  excludeSemantics: true,
                  child: Text(
                    '${index + 1}/$total',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (paused)
          Semantics(
            liveRegion: true,
            label: 'Apresentação pausada',
            excludeSemantics: true,
            child: const Center(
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
          ),
        if (error != null && error!.isNotEmpty)
          Positioned(
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            bottom: AppSpacing.lg,
            child: Semantics(
              liveRegion: true,
              label: 'Erro: $error',
              excludeSemantics: true,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Text(error!),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Slide extends StatelessWidget {
  const _Slide({
    required this.file,
    required this.isPdf,
    required this.page,
    this.transferProgress,
    this.renderWidth = 1400,
  });

  final File? file;
  final bool isPdf;
  final int page;
  final double? transferProgress;
  final int renderWidth;

  @override
  Widget build(BuildContext context) {
    final asset = file;
    if (asset == null) {
      final progress = transferProgress;
      if (progress != null) {
        final percent = (progress * 100).clamp(0, 100).round();
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 240,
                child: Semantics(
                  liveRegion: true,
                  label: 'Recebendo arquivo $percent por cento',
                  excludeSemantics: true,
                  child: LinearProgressIndicator(value: progress.clamp(0, 1)),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Recebendo arquivo… $percent%'),
            ],
          ),
        );
      }
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: AppSpacing.md),
            Text('Aguardando conteúdo…'),
          ],
        ),
      );
    }
    if (!isPdf) {
      return FittedBox(
        child: Image.file(asset, semanticLabel: 'Slide ${page + 1}'),
      );
    }
    return FutureBuilder<Uint8List>(
      future: PdfPageRenderer.render(asset.path, page, width: renderWidth),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        return FittedBox(
          child: Image.memory(
            snapshot.data!,
            semanticLabel: 'Slide ${page + 1}',
          ),
        );
      },
    );
  }
}
