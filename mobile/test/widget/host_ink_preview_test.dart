import 'dart:io';

import 'package:aid_presenter/core/theme/app_theme.dart';
import 'package:aid_presenter/features/presentation/host_ink_preview.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'HostInkPreview mantém o botão Rabiscar em um Row de largura limitada',
    (tester) async {
      // Regressão: o tema define `minimumSize: Size.fromHeight(48)`, que tem
      // largura infinita. Dentro de um `Row`, o botão recebia
      // `BoxConstraints(w=Infinity)` e a asserção de layout derrubava a tela de
      // controle inteira. O `HostInkPreview` precisa fixar a largura do botão.
      final file = File(
        '${Directory.systemTemp.path}/aid_ink_preview_regression.png',
      );
      file.writeAsBytesSync(
        img.encodePng(img.Image(width: 4, height: 3)),
      );
      addTearDown(() {
        if (file.existsSync()) file.deleteSync();
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: SizedBox(
              width: 400,
              child: HostInkPreview(
                assetPath: file.path,
                pageNumber: 1,
                isPdf: false,
                onStroke: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('Rabiscar'), findsOneWidget);
    },
  );
}
