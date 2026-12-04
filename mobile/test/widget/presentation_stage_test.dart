import 'package:aid_presenter/features/display/presentation_stage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('PresentationStage mostra nome, contador e status no cabeçalho', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: PresentationStage(
          file: null,
          isPdf: false,
          pageNumber: 1,
          name: 'Apresentação de teste',
          index: 1,
          total: 3,
          status: 'Relay · SYNC_STATE',
        ),
      ),
    );

    expect(find.text('Apresentação de teste'), findsOneWidget);
    expect(find.text('2/3'), findsOneWidget);
    expect(find.text('Relay · SYNC_STATE'), findsOneWidget);
    expect(find.text('Aguardando conteúdo…'), findsOneWidget);
  });

  testWidgets('PresentationStage oferece botão de voltar quando solicitado', (
    tester,
  ) async {
    var pressed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: PresentationStage(
          file: null,
          isPdf: false,
          pageNumber: 1,
          name: 'Teste',
          index: 0,
          total: 1,
          onBack: () => pressed = true,
        ),
      ),
    );

    await tester.tap(find.byTooltip('Controles'));
    await tester.pump();

    expect(pressed, isTrue);
  });

  testWidgets('PresentationStage mostra o progresso de transferência', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: PresentationStage(
          file: null,
          isPdf: false,
          pageNumber: 1,
          name: 'Recebendo',
          index: 0,
          total: 3,
          transferProgress: 0.5,
        ),
      ),
    );

    expect(find.text('Recebendo arquivo… 50%'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });
}
