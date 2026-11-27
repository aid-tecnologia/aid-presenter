import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// Cópia de arquivos importados para o storage privado do aplicativo.
abstract final class FileStorage {
  static const _uuid = Uuid();

  static Future<Directory> mediaDirectory() async {
    final documents = await getApplicationDocumentsDirectory();
    final directory = Directory(p.join(documents.path, 'media'));
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    return directory;
  }

  /// Copia [source] para o storage privado e devolve (caminho, nome, sha256).
  static Future<({String path, String storedName, String checksum})> copy({
    required String sourcePath,
    required String displayName,
  }) async {
    final source = File(sourcePath);
    if (!await source.exists()) {
      throw FileSystemException('Arquivo de origem não encontrado', sourcePath);
    }

    final extension = p.extension(displayName);
    final storedName = '${_uuid.v4()}$extension';
    final destination = File(p.join((await mediaDirectory()).path, storedName));
    await source.copy(destination.path);

    final checksum = sha256.convert(await destination.readAsBytes()).toString();
    return (path: destination.path, storedName: storedName, checksum: checksum);
  }

  /// Grava bytes já processados (ex.: PPTX convertido em PDF) no storage privado.
  static Future<({String path, String storedName, String checksum})> writeBytes({
    required Uint8List bytes,
    required String extension,
  }) async {
    final storedName = '${_uuid.v4()}$extension';
    final destination = File(p.join((await mediaDirectory()).path, storedName));
    await destination.writeAsBytes(bytes);
    final checksum = sha256.convert(bytes).toString();
    return (path: destination.path, storedName: storedName, checksum: checksum);
  }

  static Future<File> thumbnailFile(String id) async =>
      File(p.join((await mediaDirectory()).path, '$id.png'));

  static Future<void> delete(String path) async {
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }
}
