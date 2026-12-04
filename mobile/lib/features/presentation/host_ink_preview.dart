import 'dart:io';
import 'dart:typed_data';

import 'package:aid_presenter/core/theme/app_spacing.dart';
import 'package:aid_presenter/features/presentation/ink_canvas.dart';
import 'package:aid_presenter/features/presentation/ink_controller.dart';
import 'package:aid_presenter/infrastructure/media/pdf_page_renderer.dart';
import 'package:aid_presenter/shared/models/ink_stroke.dart';
import 'package:material_ui/material_ui.dart';

/// Monitor do slide atual no HOST, com acesso ao modo de rabisco em tela cheia.
///
/// O desenho acontece em uma rota própria, sem rolagem, para que o gesto não
/// dispute com o `SingleChildScrollView` da tela de controle.
class HostInkPreview extends StatelessWidget {
  const HostInkPreview({
    required this.assetPath,
    required this.pageNumber,
    required this.isPdf,
    required this.onStroke,
    super.key,
  });

  final String assetPath;
  final int pageNumber;
  final bool isPdf;
  final void Function(InkStroke stroke) onStroke;

  void _openFullscreen(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FullscreenInkPage(
          assetPath: assetPath,
          pageNumber: pageNumber,
          isPdf: isPdf,
          onStroke: onStroke,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 4 / 3,
            child: _PreviewSlide(
              path: assetPath,
              page: pageNumber,
              isPdf: isPdf,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Monitor do slide · traço some em 5 s no tablet.',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
                OutlinedButton.icon(
                  // O tema define `minimumSize` com largura infinita para os
                  // botões ocuparem a tela toda. Dentro de um `Row` isso vira
                  // `BoxConstraints(w=Infinity)` e quebra o layout, então aqui
                  // a largura volta a ser intrínseca.
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                  ),
                  icon: const Icon(Icons.edit),
                  label: const Text('Rabiscar'),
                  onPressed: () => _openFullscreen(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Tela de desenho em tela cheia: sem rolagem, sem disputa de gestos.
class FullscreenInkPage extends StatefulWidget {
  const FullscreenInkPage({
    required this.assetPath,
    required this.pageNumber,
    required this.isPdf,
    required this.onStroke,
    super.key,
  });

  final String assetPath;
  final int pageNumber;
  final bool isPdf;
  final void Function(InkStroke stroke) onStroke;

  @override
  State<FullscreenInkPage> createState() => _FullscreenInkPageState();
}

class _FullscreenInkPageState extends State<FullscreenInkPage> {
  final _ink = InkController();

  @override
  void initState() {
    super.initState();
    _ink.onSnapshot = widget.onStroke;
  }

  @override
  void dispose() {
    _ink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Center(
              child: _PreviewSlide(
                path: widget.assetPath,
                page: widget.pageNumber,
                isPdf: widget.isPdf,
              ),
            ),
            InkCanvas(controller: _ink),
            Positioned(
              top: AppSpacing.sm,
              left: AppSpacing.sm,
              child: IconButton(
                tooltip: 'Voltar',
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            Positioned(
              top: AppSpacing.sm,
              right: AppSpacing.sm,
              child: IconButton(
                tooltip: 'Limpar rabisco',
                icon: const Icon(Icons.cleaning_services, color: Colors.white),
                onPressed: _ink.clear,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewSlide extends StatelessWidget {
  const _PreviewSlide({
    required this.path,
    required this.page,
    required this.isPdf,
  });

  final String path;
  final int page;
  final bool isPdf;

  @override
  Widget build(BuildContext context) {
    if (!isPdf) {
      return Container(
        color: Colors.white,
        child: FittedBox(child: Image.file(File(path))),
      );
    }
    return FutureBuilder<Uint8List>(
      future: PdfPageRenderer.render(path, page),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        return Container(
          color: Colors.white,
          child: FittedBox(child: Image.memory(snapshot.data!)),
        );
      },
    );
  }
}
