import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aid_presenter/app/app.dart';

void main() {
  testWidgets('mostra a navegação inferior e troca de aba', (tester) async {
    await tester.pumpWidget(const AidPresenterApp());

    expect(find.text('Início'), findsWidgets);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Biblioteca'), findsOneWidget);
    expect(find.text('Dispositivos'), findsOneWidget);

    await tester.tap(find.text('Biblioteca'));
    await tester.pumpAndSettle();

    expect(
      find.text('Importação e organização de arquivos — Fase 1.'),
      findsOneWidget,
    );
  });
}
