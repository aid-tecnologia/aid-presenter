import 'dart:io';

import 'package:aid_presenter/domain/entities/media_asset.dart';
import 'package:aid_presenter/domain/repositories/media_asset_repository.dart';
import 'package:aid_presenter/infrastructure/media/media_inspector.dart';
import 'package:aid_presenter/infrastructure/storage/file_storage.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

/// Importa arquivos via SAF, copia para storage privado e registra metadados.
class ImportMediaService {
  const ImportMediaService(this._repository);

  final MediaAssetRepository _repository;
  static const _uuid = Uuid();
  static const _allowedExtensions = ['pdf', 'jpg', 'jpeg', 'png', 'webp'];

  Future<List<MediaAsset>> pickAndImport() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: _allowedExtensions,
    );

    final imported = <MediaAsset>[];
    for (final file in files) {
      final path = file.path;
      if (path == null) continue;
      final extension = p.extension(path).replaceFirst('.', '').toLowerCase();
      final type = MediaTypeX.fromExtension(extension);
      if (type == null) continue;

      final copied = await FileStorage.copy(
        sourcePath: path,
        displayName: file.name,
      );
      final pageCount = await MediaInspector.pageCount(copied.path, type);
      final id = _uuid.v4();

      final thumbnailBytes = await MediaInspector.thumbnail(copied.path, type);
      String? thumbnailPath;
      if (thumbnailBytes != null) {
        final thumbnailFile = await FileStorage.thumbnailFile(id);
        await thumbnailFile.writeAsBytes(thumbnailBytes);
        thumbnailPath = thumbnailFile.path;
      }

      final asset = MediaAsset(
        id: id,
        name: file.name,
        type: type,
        localPath: copied.path,
        fileSize: await File(path).length(),
        checksum: copied.checksum,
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
