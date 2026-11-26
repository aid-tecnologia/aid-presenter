import 'dart:io';

import 'package:aid_presenter/infrastructure/storage/display_cache.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('cache LRU remove arquivos antigos e suporta limpeza', () async {
    final directory = await Directory.systemTemp.createTemp('aid_cache_test_');
    final cache = DisplayCache(directoryOverride: directory, maxBytes: 100);

    await cache.put('a', List<int>.filled(60, 1));
    await cache.put('b', List<int>.filled(60, 2));

    expect(await cache.get('a'), isNull);
    expect(await cache.get('b'), isNotNull);

    await cache.clear();
    expect(directory.listSync(), isEmpty);
    await directory.delete(recursive: true);
  });
}
