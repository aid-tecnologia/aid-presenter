import 'dart:convert';
import 'dart:io';

import 'package:aid_presenter/features/display/display_slide_prefetch.dart';
import 'package:aid_presenter/infrastructure/storage/display_cache.dart';
import 'package:aid_presenter/infrastructure/transport/wifi/wifi_display_client.dart';
import 'package:aid_presenter/shared/models/presentation_descriptor.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeDisplayClient extends WifiDisplayClient {
  _FakeDisplayClient(this.cache);

  final DisplayCache cache;
  final downloadedAssets = <String>[];

  @override
  Future<File> download(
    SlideAssetDescriptor asset, {
    void Function(double progress)? onProgress,
  }) async {
    downloadedAssets.add(asset.assetId);
    return cache.put(
      asset.assetId,
      base64Decode(_onePixelPng),
      extension: asset.isPdf ? '.pdf' : '.img',
    );
  }
}

const _onePixelPng =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=';

SlideAssetDescriptor _asset(String id) => SlideAssetDescriptor(
  assetId: id,
  name: '$id.png',
  type: 'image',
  url: 'http://host.invalid/$id',
  checksum: 'checksum-$id',
  pageCount: 1,
  pageStart: 1,
  pageEnd: 1,
);

void main() {
  late Directory directory;
  late DisplayCache cache;
  late _FakeDisplayClient client;
  late PresentationDescriptor descriptor;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('aid_prefetch_');
    cache = DisplayCache(directoryOverride: directory);
    client = _FakeDisplayClient(cache);
    descriptor = PresentationDescriptor(
      id: 'presentation',
      name: 'Três slides',
      items: [_asset('first'), _asset('second'), _asset('third')],
    );
  });

  tearDown(() async {
    await client.dispose();
    await directory.delete(recursive: true);
  });

  test('baixa somente o próximo slide', () async {
    await prefetchNextDisplaySlide(
      descriptor: descriptor,
      currentIndex: 0,
      cache: cache,
      source: client,
    );

    expect(client.downloadedAssets, ['second']);
    expect(await cache.get('second', extension: '.img'), isNotNull);
    expect(await cache.get('third', extension: '.img'), isNull);
  });

  test('não baixa novamente um próximo slide já cacheado', () async {
    await cache.put('second', base64Decode(_onePixelPng), extension: '.img');

    await prefetchNextDisplaySlide(
      descriptor: descriptor,
      currentIndex: 0,
      cache: cache,
      source: client,
    );

    expect(client.downloadedAssets, isEmpty);
  });

  test('não faz nada no último slide ou sem transporte Wi-Fi', () async {
    await prefetchNextDisplaySlide(
      descriptor: descriptor,
      currentIndex: 2,
      cache: cache,
      source: client,
    );
    await prefetchNextDisplaySlide(
      descriptor: descriptor,
      currentIndex: 0,
      cache: cache,
      source: null,
    );

    expect(client.downloadedAssets, isEmpty);
  });
}
