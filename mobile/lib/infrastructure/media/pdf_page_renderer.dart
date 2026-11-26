import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:pdfrx/pdfrx.dart';

/// Renderiza uma página de PDF em PNG para exibição na apresentação.
abstract final class PdfPageRenderer {
  static Future<Uint8List> render(
    String path,
    int pageNumber, {
    int width = 1400,
  }) async {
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
        final image = img.Image(width: rendered.width, height: rendered.height);
        final pixels = rendered.pixels;
        for (var y = 0; y < rendered.height; y++) {
          for (var x = 0; x < rendered.width; x++) {
            final index = (y * rendered.width + x) * 4;
            image.setPixelRgba(
              x,
              y,
              pixels[index + 2],
              pixels[index + 1],
              pixels[index],
              255,
            );
          }
        }
        return img.encodePng(image);
      } finally {
        rendered.dispose();
      }
    } finally {
      await document.dispose();
    }
  }
}
