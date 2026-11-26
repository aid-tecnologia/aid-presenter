import 'dart:io';
import 'dart:typed_data';

import 'package:aid_presenter/domain/entities/media_asset.dart';
import 'package:image/image.dart' as img;
import 'package:pdfrx/pdfrx.dart';

/// Contagem de páginas e geração de miniaturas para PDFs e imagens.
abstract final class MediaInspector {
  static const int thumbnailWidth = 320;

  static Future<int> pageCount(String path, MediaType type) async {
    if (type == MediaType.image) return 1;
    final document = await PdfDocument.openFile(path);
    try {
      return document.pages.length;
    } finally {
      await document.dispose();
    }
  }

  static Future<Uint8List?> thumbnail(String path, MediaType type) async {
    if (type == MediaType.image) {
      final decoded = img.decodeImage(await File(path).readAsBytes());
      if (decoded == null) return null;
      return img.encodePng(img.copyResize(decoded, width: thumbnailWidth));
    }

    final document = await PdfDocument.openFile(path);
    try {
      if (document.pages.isEmpty) return null;
      final page = document.pages.first;
      final rendered = await page.render(width: thumbnailWidth);
      if (rendered == null) return null;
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
