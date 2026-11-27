import 'dart:io';

import 'package:aid_presenter/domain/entities/media_asset.dart';
import 'package:aid_presenter/domain/repositories/media_asset_repository.dart';
import 'package:aid_presenter/infrastructure/media/media_inspector.dart';
import 'package:aid_presenter/infrastructure/media/pptx_converter.dart';
import 'package:aid_presenter/infrastructure/storage/file_storage.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

/// Importa arquivos via SAF, copia para storage privado e registra metadados.
///
/// PPTX é convertido para PDF no dispositivo (suporte limitado, ADR 0007):
/// o arquivo resultante segue exatamente o mesmo pipeline dos PDFs.
class ImportMediaService {
  ImportMediaService(this._repository);

  final MediaAssetRepository _repository;
  static const _uuid = Uuid();
  static const _allowedExtensions = [
    'pdf',
    'jpg',
    'jpeg',
    'png',
    'webp',
    'pptx',
  ];

  /// Quantos PPTX foram convertidos na última importação.
  int lastPptxConversions = 0;

  Future<List<MediaAsset>> pickAndImport() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: _allowedExtensions,
    );
    return importPaths(
      [for (final file in files) if (file.path != null) file.path!],
      names: [for (final file in files) file.name],
    );
  }

  /// Importa uma lista de caminhos já selecionados (usado em testes e POCs).
  Future<List<MediaAsset>> importPaths(
    List<String> paths, {
    List<String>? names,
  }) async {
    lastPptxConversions = 0;
    final imported = <MediaAsset>[];

    for (var position = 0; position < paths.length; position++) {
      final path = paths[position];
      final originalName =
          names != null && position < names.length
              ? names[position]
              : p.basename(path);
      final extension = p.extension(path).replaceFirst('.', '').toLowerCase();
      final isPptx = extension == 'pptx';
      final type = isPptx
          ? MediaType.pdf
          : MediaTypeX.fromExtension(extension);
      if (type == null) continue;

      late final ({String path, String storedName, String checksum}) stored;
      late final String displayName;
      late final int pageCount;
      late final int fileSize;

      if (isPptx) {
        final sourceBytes = await File(path).readAsBytes();
        final pdfBytes = await PptxConverter().convert(sourceBytes);
        pageCount = PptxConverter.pageCount(pdfBytes);
        stored = await FileStorage.writeBytes(
          bytes: pdfBytes,
          extension: '.pdf',
        );
        displayName = '${p.basenameWithoutExtension(originalName)}.pdf';
        fileSize = pdfBytes.length;
        lastPptxConversions++;
      } else {
        stored = await FileStorage.copy(
          sourcePath: path,
          displayName: originalName,
        );
        displayName = originalName;
        pageCount = await MediaInspector.pageCount(stored.path, type);
        fileSize = await File(path).length();
      }

      final id = _uuid.v4();
      final thumbnailBytes = await MediaInspector.thumbnail(stored.path, type);
      String? thumbnailPath;
      if (thumbnailBytes != null) {
        final thumbnailFile = await FileStorage.thumbnailFile(id);
        await thumbnailFile.writeAsBytes(thumbnailBytes);
        thumbnailPath = thumbnailFile.path;
      }

      final asset = MediaAsset(
        id: id,
        name: displayName,
        type: type,
        localPath: stored.path,
        fileSize: fileSize,
        checksum: stored.checksum,
        pageCount: pageCount,
        thumbnailPath: thumbnailPath,
        createdAt: DateTime.now(),
      );
      await _repository.insert(asset);
      imported.add(asset);
    }
    return imported;
  }
}
