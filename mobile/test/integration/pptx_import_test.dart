import 'dart:convert';
import 'dart:io';

import 'package:aid_presenter/domain/entities/media_asset.dart';
import 'package:aid_presenter/domain/repositories/media_asset_repository.dart';
import 'package:aid_presenter/features/library/import_media_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeRepository implements MediaAssetRepository {
  final assets = <MediaAsset>[];

  @override
  Stream<List<MediaAsset>> watchAll() => Stream.value(assets);

  @override
  Future<List<MediaAsset>> getAll() async => assets;

  @override
  Future<MediaAsset?> getById(String id) async =>
      assets.where((a) => a.id == id).cast<MediaAsset?>().firstOrNull;

  @override
  Future<void> insert(MediaAsset asset) async => assets.add(asset);

  @override
  Future<void> rename(String id, String name) async {}

  @override
  Future<void> delete(String id) async => assets.removeWhere((a) => a.id == id);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final channel in const [
    'plugins.flutter.io/path_provider_android',
    'plugins.flutter.io/path_provider',
  ]) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(MethodChannel(channel), (call) async {
      return Directory.systemTemp.path;
    });
  }

  test('importa PPTX convertendo para PDF com metadados coerentes', () async {
    final repository = _FakeRepository();
    final service = ImportMediaService(repository);

    final imported = await service.importPaths([
      'test/fixtures/pptx/table_test.pptx',
    ], names: ['Tabela.pptx']);

    expect(imported, hasLength(1));
    final asset = imported.single;
    expect(asset.type, MediaType.pdf);
    expect(asset.name, 'Tabela.pdf');
    expect(asset.pageCount, greaterThanOrEqualTo(1));
    expect(asset.fileSize, greaterThan(0));
    expect(asset.checksum, isNotEmpty);
    expect(service.lastPptxConversions, 1);

    final bytes = File(asset.localPath).readAsBytesSync();
    expect(utf8.decode(bytes.sublist(0, 5)), '%PDF-');
    expect(repository.assets, hasLength(1));
  });

  test('importar PDF nao conta como conversao PPTX', () async {
    final service = ImportMediaService(_FakeRepository());

    final imported = await service.importPaths(['assets/pocs/sample.pdf']);

    expect(imported, hasLength(1));
    expect(imported.single.type, MediaType.pdf);
    expect(service.lastPptxConversions, 0);
  });
}
