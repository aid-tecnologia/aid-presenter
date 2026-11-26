import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

/// Prova de conceito da Fase 0: copiar um arquivo para storage privado e
/// validar a integridade por SHA-256. A importação via SAF será feita na Fase 1.
void main() {
  test('cópia para storage privado preserva o SHA-256', () async {
    final source = File('assets/pocs/sample.pdf');
    final bytes = await source.readAsBytes();
    final originalHash = sha256.convert(bytes).toString();

    final tempDir = await Directory.systemTemp.createTemp('aid_poc_');
    final copy = File('${tempDir.path}/sample.pdf');
    await copy.writeAsBytes(bytes);

    final copiedHash = sha256.convert(await copy.readAsBytes()).toString();

    expect(copiedHash, originalHash);
    expect(copiedHash, hasLength(64));

    await tempDir.delete(recursive: true);
  });
}
