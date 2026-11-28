import 'dart:io';
import 'dart:typed_data';

import 'package:aid_presenter/core/theme/app_spacing.dart';
import 'package:aid_presenter/features/presentation/ink_canvas.dart';
import 'package:aid_presenter/features/presentation/ink_controller.dart';
import 'package:aid_presenter/infrastructure/media/pdf_page_renderer.dart';
import 'package:aid_presenter/shared/models/ink_stroke.dart';
import 'package:material_ui/material_ui.dart';

/// Monitor do slide atual no HOST, com rabisco temporário enviado ao DISPLAY.
class HostInkPreview extends StatefulWidget {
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

  @override
  State<HostInkPreview> createState() => _HostInkPreviewState();
}

class _HostInkPreviewState extends State<HostInkPreview> {
  final _ink = InkController();

  @override
  void initState() {
    super.initState();
    _ink.onSnapshot = widget.onStroke;
  }

  @override
  void didUpdateWidget(covariant HostInkPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    _ink.onSnapshot = widget.onStroke;
  }

  @override
  void dispose() {
    _ink.dispose();
    super.dispose();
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
            child: Stack(
              fit: StackFit.expand,
              children: [
                _PreviewSlide(
                  path: widget.assetPath,
                  page: widget.pageNumber,
                  isPdf: widget.isPdf,
                ),
                InkCanvas(controller: _ink),
              ],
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
                    'Desenhe sobre o slide — some em 5 s no tablet.',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
                IconButton(
                  tooltip: 'Limpar rabisco',
                  icon: const Icon(Icons.cleaning_services),
                  onPressed: _ink.clear,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewSlide extends StatelessWidget {
  const _PreviewSlide({required this.path, required this.page, required this.isPdf});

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
