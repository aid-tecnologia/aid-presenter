import 'dart:io';

import 'package:aid_presenter/app/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';

/// Visualização de um arquivo da biblioteca (imagem ou PDF).
class MediaViewerPage extends ConsumerWidget {
  const MediaViewerPage({required this.assetId, super.key});

  final String assetId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final assetsAsync = ref.watch(mediaAssetsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Visualizar')),
      body: assetsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Erro: $error')),
        data: (assets) {
          final asset = assets.where((item) => item.id == assetId).toList();
          if (asset.isEmpty) {
            return const Center(child: Text('Arquivo não encontrado'));
          }
          final file = asset.first;
          if (!file.isPdf) {
            return InteractiveViewer(
              child: Center(child: Image.file(File(file.localPath))),
            );
          }
          return PdfViewer.file(file.localPath);
        },
      ),
    );
  }
}
