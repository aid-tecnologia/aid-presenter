import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:quds_office_engine/quds_office_engine.dart';

/// Converte PPTX em PDF no dispositivo, reaproveitando o pipeline de PDF.
///
/// A fonte embarcada é usada para subsetting; o resultado é um PDF 1.7 com
/// uma página por slide, sem alterar o protocolo de apresentação.
class PptxConverter {
  PptxConverter({this.fontBytes, this.fontPath});

  final Uint8List? fontBytes;
  final String? fontPath;

  static const String defaultFontAsset = 'assets/fonts/Roboto-Regular.ttf';

  Future<Uint8List> _loadFont() async {
    final provided = fontBytes;
    if (provided != null) return provided;
    final path = fontPath;
    if (path != null) return File(path).readAsBytes();
    final data = await rootBundle.load(defaultFontAsset);
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }

  Future<Uint8List> convert(Uint8List pptxBytes) async {
    final font = SfntFont.parse(await _loadFont());
    return OfficePdfExport.fromBytes(
      pptxBytes,
      font: font,
      title: 'Apresentação PPTX',
    );
  }

  /// Número de páginas do PDF gerado (um slide por página).
  static int pageCount(Uint8List pdfBytes) => PdfFile.open(pdfBytes).pageCount;
}
