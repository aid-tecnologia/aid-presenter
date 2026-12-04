import 'package:aid_presenter/app/providers.dart';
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

import 'golden_helpers.dart';

void _noop() {}

Widget _emptyDataApp(Widget home) {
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
    child: themedApp(home),
  );
}

void main() {
  setUpAll(loadAppFont);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('golden da Home vazia', (tester) async {
    await useSurface(tester, const Size(420, 900));
    await tester.pumpWidget(_emptyDataApp(const HomePage()));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(HomePage),
      matchesGoldenFile('goldens/home_empty.png'),
    );
  });

  testWidgets('golden do histórico vazio', (tester) async {
    await useSurface(tester, const Size(420, 900));
    await tester.pumpWidget(_emptyDataApp(const HistoryPage()));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(HistoryPage),
      matchesGoldenFile('goldens/history_empty.png'),
    );
  });

  testWidgets('golden do palco de apresentação', (tester) async {
    await useSurface(tester, const Size(420, 900));

    await tester.pumpWidget(
      themedApp(
        const Scaffold(
          body: TickerMode(
            enabled: false,
            child: PresentationStage(
              file: null,
              isPdf: false,
              pageNumber: 0,
              name: 'Apresentação de teste',
              index: 1,
              total: 3,
              status: 'Relay · SYNC_STATE',
              paused: true,
              onBack: _noop,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(PresentationStage),
      matchesGoldenFile('goldens/presentation_stage.png'),
    );
  });

  testWidgets('golden do cronômetro', (tester) async {
    await useSurface(tester, const Size(420, 900));
    await tester.pumpWidget(
      ProviderScope(
        child: themedApp(
          const Scaffold(
            body: Center(
              child: PresentationTimerBar(
                presentationId: 'apresentacao-1',
                slideIndex: 0,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    await expectLater(
      find.byType(PresentationTimerBar),
      matchesGoldenFile('goldens/timer_bar.png'),
    );

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
