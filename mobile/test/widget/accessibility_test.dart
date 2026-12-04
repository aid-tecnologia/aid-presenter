import 'package:aid_presenter/app/providers.dart';
import 'package:aid_presenter/core/theme/app_theme.dart';
import 'package:aid_presenter/domain/entities/media_asset.dart';
import 'package:aid_presenter/domain/entities/presentation.dart';
import 'package:aid_presenter/domain/entities/presentation_session.dart';
import 'package:aid_presenter/features/display/presentation_stage.dart';
import 'package:aid_presenter/features/history/history_page.dart';
import 'package:aid_presenter/features/home/home_page.dart';
import 'package:aid_presenter/features/presentation/presentation_timer_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _app(Widget home, {double textScale = 1}) {
  return ProviderScope(
    overrides: [
      mediaAssetsProvider.overrideWith((ref) => Stream.value(<MediaAsset>[])),
      presentationsProvider.overrideWith(
        (ref) => Stream.value(<Presentation>[]),
      ),
      presentationHistoryProvider.overrideWith(
        (ref) => Stream.value(<PresentationSession>[]),
      ),
    ],
    child: MaterialApp(
      theme: AppTheme.light,
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: home,
      ),
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('cabeçalho do palco anuncia o slide atual', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      const MaterialApp(
        home: PresentationStage(
          file: null,
          isPdf: false,
          pageNumber: 1,
          name: 'Apresentação de teste',
          index: 1,
          total: 3,
        ),
      ),
    );

    expect(find.bySemanticsLabel('Slide 2 de 3'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('pausa é anunciada como região viva', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      const MaterialApp(
        home: PresentationStage(
          file: null,
          isPdf: false,
          pageNumber: 0,
          name: 'Teste',
          index: 0,
          total: 1,
          paused: true,
        ),
      ),
    );

    expect(find.bySemanticsLabel('Apresentação pausada'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('cronômetro expõe rótulo falado e alvo de 48 dp', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: Center(
              child: PresentationTimerBar(
                presentationId: 'p1',
                slideIndex: 0,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(
      find.bySemanticsLabel(
        'Tempo total 0 segundos. Tempo do slide 0 segundos.',
      ),
      findsOneWidget,
    );
    final button = tester.getSize(find.byTooltip('Alertas de tempo'));
    expect(button.width, greaterThanOrEqualTo(48));
    expect(button.height, greaterThanOrEqualTo(48));

    handle.dispose();
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Home renderiza com texto ampliado em 200%', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app(const HomePage(), textScale: 2));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.takeException(), isNull);
    expect(find.text('AID Presenter'), findsOneWidget);
  });

  testWidgets('Histórico vazio renderiza com texto ampliado em 200%', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app(const HistoryPage(), textScale: 2));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.takeException(), isNull);
    expect(find.text('Histórico'), findsOneWidget);
  });

  testWidgets('alvos de toque da Home seguem o guia Android', (tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app(const HomePage()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  });
}
