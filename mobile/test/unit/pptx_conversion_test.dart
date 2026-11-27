import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:aid_presenter/infrastructure/media/pptx_converter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const fixtureDir = 'test/fixtures/pptx';
  const fontPath = 'assets/fonts/Roboto-Regular.ttf';
  const fixtures = [
    'table_test.pptx',
    'picture-transparency.pptx',
    'text-highlight.pptx',
  ];

  for (final fixture in fixtures) {
    test('converte $fixture para PDF com páginas válidas', () async {
      final source = File('$fixtureDir/$fixture').readAsBytesSync();
      final converter = PptxConverter(fontPath: fontPath);

      final pdf = await converter.convert(source);

      expect(utf8.decode(pdf.sublist(0, 5)), '%PDF-');
      expect(pdf.length, greaterThan(1000));
      expect(PptxConverter.pageCount(pdf), greaterThanOrEqualTo(1));
    });
  }

  test('rejeita arquivo que não é um pacote Office', () async {
    final converter = PptxConverter(fontPath: fontPath);
    final invalid = Uint8List.fromList(utf8.encode('isto nao e um pptx'));

    expect(
      () => converter.convert(invalid),
      throwsA(isA<Exception>()),
    );
  });
}
