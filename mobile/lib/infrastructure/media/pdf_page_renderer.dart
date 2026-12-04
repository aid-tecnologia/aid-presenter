import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:pdfrx/pdfrx.dart';

/// Renderiza uma página de PDF em PNG para exibição na apresentação.
///
/// O resultado é cacheado por (arquivo, página, largura). Chamar [render] em
/// todo `build` de um `FutureBuilder` é seguro: a partir da segunda chamada a
/// mesma `Future` é devolvida, sem re-renderizar nem reconstruir a imagem.
///
/// A conversão dos pixels BGRA para PNG roda em um isolate separado para não
/// bloquear o isolate de UI (que é o que trava o app em PDFs grandes).
abstract final class PdfPageRenderer {
  static const int _maxCachedPages = 12;
  static final Map<String, Future<Uint8List>> _cache = {};

  static Future<Uint8List> render(
    String path,
    int pageNumber, {
    int width = 1400,
  }) {
    final key = '$path|$pageNumber|$width';
    final cached = _cache[key];
    if (cached != null) return cached;

    final future = _render(path, pageNumber, width);
    _cache[key] = future;
    // Mantém o cache com tamanho limitado, removendo o mais antigo.
    while (_cache.length > _maxCachedPages) {
      _cache.remove(_cache.keys.first);
    }
    // Falhas não ficam em cache, para permitir nova tentativa.
    future.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {
        if (identical(_cache[key], future)) _cache.remove(key);
      },
    );
    return future;
  }

  /// Limpa o cache (usado em testes e ao trocar de apresentação).
  static void clearCache() => _cache.clear();

  static Future<Uint8List> _render(
    String path,
    int pageNumber,
    int width,
  ) async {
    final document = await PdfDocument.openFile(path);
    try {
      if (pageNumber < 1 || pageNumber > document.pages.length) {
        throw RangeError.range(pageNumber, 1, document.pages.length);
      }
      final rendered = await document.pages[pageNumber - 1].render(
        width: width,
      );
      if (rendered == null) {
        throw StateError('Não foi possível renderizar a página $pageNumber');
      }
      try {
        final pixels = rendered.pixels;
        final pixelWidth = rendered.width;
        final pixelHeight = rendered.height;
        return await Isolate.run(
          () => _encodeBgraAsPng(pixels, pixelWidth, pixelHeight),
        );
      } finally {
        rendered.dispose();
      }
    } finally {
      await document.dispose();
    }
  }

  /// Executa fora do isolate de UI: converte BGRA em RGBA e codifica em PNG.
  static Uint8List _encodeBgraAsPng(Uint8List pixels, int width, int height) {
    final image = img.Image(width: width, height: height);
    for (var y = 0; y < height; y++) {
      var index = y * width * 4;
      for (var x = 0; x < width; x++) {
        image.setPixelRgba(
          x,
          y,
          pixels[index + 2],
          pixels[index + 1],
          pixels[index],
          255,
        );
        index += 4;
      }
    }
    return img.encodePng(image);
  }
}
