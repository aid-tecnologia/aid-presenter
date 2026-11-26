import 'dart:io';

import 'package:aid_presenter/shared/protocols/protocol_limits.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Cache local do DISPLAY com política LRU e limite de 128 MB.
class DisplayCache {
  DisplayCache({
    this.directoryOverride,
    this.maxBytes = ProtocolLimits.maxCacheBytes,
  });

  final Directory? directoryOverride;
  final int maxBytes;

  Future<Directory> get resolvedDirectory async {
    if (directoryOverride != null) return directoryOverride!;
    final documents = await getApplicationDocumentsDirectory();
    final cache = Directory(p.join(documents.path, 'display_cache'));
    if (!await cache.exists()) await cache.create(recursive: true);
    return cache;
  }

  /// Grava os bytes e remove os arquivos mais antigos até respeitar o limite.
  Future<File> put(
    String key,
    List<int> bytes, {
    String extension = '.bin',
  }) async {
    final dir = await resolvedDirectory;
    final safeName = key.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final file = File(p.join(dir.path, '$safeName$extension'));
    await file.writeAsBytes(bytes);
    await trim();
    return file;
  }

  Future<File?> get(String key, {String extension = '.bin'}) async {
    final dir = await resolvedDirectory;
    final safeName = key.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final file = File(p.join(dir.path, '$safeName$extension'));
    if (!await file.exists()) return null;
    await file.setLastAccessed(DateTime.now());
    return file;
  }

  /// Remove arquivos antigos até o total ficar abaixo de [maxBytes].
  Future<void> trim() async {
    final dir = await resolvedDirectory;
    final files = dir.listSync().whereType<File>().toList()
      ..sort((a, b) => a.statSync().modified.compareTo(b.statSync().modified));

    var total = files.fold<int>(0, (sum, file) => sum + file.lengthSync());
    for (final file in files) {
      if (total <= maxBytes) break;
      final size = file.lengthSync();
      await file.delete();
      total -= size;
    }
  }

  /// Limpeza explícita de arquivos temporários.
  Future<void> clear() async {
    final dir = await resolvedDirectory;
    for (final file in dir.listSync().whereType<File>()) {
      await file.delete();
    }
  }
}
