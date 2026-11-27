import 'dart:io';
import 'dart:typed_data';

import 'package:quds_office_engine/quds_office_engine.dart';

/// Gera os PDFs convertidos usados como evidência da POC de PPTX.
/// Script independente de Flutter: usa apenas Dart e o motor de escritório.
Future<void> main(List<String> args) async {
  final output = args.isEmpty ? 'build/pptx_poc' : args.first;
  Directory(output).createSync(recursive: true);

  const fixtures = [
    'table_test.pptx',
    'picture-transparency.pptx',
    'text-highlight.pptx',
  ];

  final font = SfntFont.parse(
    File('assets/fonts/Roboto-Regular.ttf').readAsBytesSync(),
  );
  for (final fixture in fixtures) {
    final Uint8List bytes =
        File('test/fixtures/pptx/$fixture').readAsBytesSync();
    final pdf = OfficePdfExport.fromBytes(bytes, font: font);
    final name = fixture.replaceAll('.pptx', '.pdf');
    File('$output/$name').writeAsBytesSync(pdf);
    // ignore: avoid_print
    print('$fixture -> $name (${pdf.length} bytes, '
        '${PdfFile.open(pdf).pageCount} páginas)');
  }
}
