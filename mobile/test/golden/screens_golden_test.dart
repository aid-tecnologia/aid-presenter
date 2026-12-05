import 'package:aid_presenter/app/providers.dart';
import 'package:aid_presenter/domain/entities/media_asset.dart';
import 'package:aid_presenter/features/display/display_connect_page.dart';
import 'package:aid_presenter/features/display/display_session_page.dart';
import 'package:aid_presenter/features/display/presentation_stage.dart';
import 'package:aid_presenter/features/host/devices_page.dart';
import 'package:aid_presenter/features/library/library_page.dart';
import 'package:aid_presenter/features/presentation/create_presentation_page.dart';
import 'package:aid_presenter/features/settings/settings_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'golden_helpers.dart';

void _noop() {}

final _now = DateTime(2026);

final _assets = <MediaAsset>[
  MediaAsset(
    id: 'pdf',
    name: 'proposta.pdf',
    type: MediaType.pdf,
    localPath: '/tmp/proposta.pdf',
    fileSize: 1024,
    checksum: 'a',
    pageCount: 8,
    createdAt: _now,
  ),
  MediaAsset(
    id: 'image',
    name: 'abertura.png',
    type: MediaType.image,
    localPath: '/tmp/abertura.png',
    fileSize: 512,
    checksum: 'b',
    pageCount: 1,
    createdAt: _now,
  ),
];

Widget _libraryApp(Widget home) => ProviderScope(
  overrides: [mediaAssetsProvider.overrideWith((ref) => Stream.value(_assets))],
  child: themedApp(home),
);

void main() {
  setUpAll(loadAppFont);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('golden da biblioteca — spec 02', (tester) async {
    await useSurface(tester, const Size(420, 900));
    await tester.pumpWidget(_libraryApp(const LibraryPage()));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(LibraryPage),
      matchesGoldenFile('goldens/library_filled.png'),
    );
  });

  testWidgets('golden de criar apresentação — spec 03', (tester) async {
    await useSurface(tester, const Size(420, 900));
    await tester.pumpWidget(
      _libraryApp(
        const CreatePresentationPage(initialAssetIds: ['pdf', 'image']),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(CreatePresentationPage),
      matchesGoldenFile('goldens/create_presentation.png'),
    );
  });

  testWidgets('golden da conexão — spec 04', (tester) async {
    await useSurface(tester, const Size(420, 900));
    await tester.pumpWidget(
      ProviderScope(child: themedApp(const DevicesPage())),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(DevicesPage),
      matchesGoldenFile('goldens/devices_connect.png'),
    );
  });

  testWidgets('golden da entrada DISPLAY Wi-Fi — spec 09', (tester) async {
    await useSurface(tester, const Size(420, 900));
    await tester.pumpWidget(
      ProviderScope(
        child: themedApp(
          const DisplayConnectPage(initial: DisplayTransportKind.wifi),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(DisplayConnectPage),
      matchesGoldenFile('goldens/display_connect_wifi.png'),
    );
  });

  testWidgets('golden do Bluetooth desativado — spec 04', (tester) async {
    await useSurface(tester, const Size(420, 900));
    await tester.pumpWidget(
      ProviderScope(
        child: themedApp(
          const DisplayConnectPage(initial: DisplayTransportKind.bluetooth),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(DisplayConnectPage),
      matchesGoldenFile('goldens/display_connect_bluetooth_off.png'),
    );
  });

  testWidgets('golden da entrada DISPLAY por Relay', (tester) async {
    await useSurface(tester, const Size(420, 900));
    await tester.pumpWidget(
      ProviderScope(
        child: themedApp(
          const DisplayConnectPage(initial: DisplayTransportKind.relay),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(DisplayConnectPage),
      matchesGoldenFile('goldens/display_connect_relay.png'),
    );
  });

  testWidgets('golden do DISPLAY aguardando apresentação — spec 10', (
    tester,
  ) async {
    await useSurface(tester, const Size(420, 900));
    await tester.pumpWidget(
      ProviderScope(child: themedApp(const DisplaySessionPage())),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(DisplaySessionPage),
      matchesGoldenFile('goldens/display_waiting.png'),
    );
  });

  testWidgets('golden das configurações — spec 08', (tester) async {
    await useSurface(tester, const Size(420, 900));
    await tester.pumpWidget(
      ProviderScope(child: themedApp(const SettingsPage())),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(SettingsPage),
      matchesGoldenFile('goldens/settings.png'),
    );
  });

  testWidgets('golden de tela cheia no formato paisagem — spec 11', (
    tester,
  ) async {
    await useSurface(tester, const Size(900, 420));
    await tester.pumpWidget(
      themedApp(
        Scaffold(
          body: TickerMode(
            enabled: false,
            child: PresentationStage(
              file: null,
              isPdf: false,
              pageNumber: 0,
              name: 'Apresentação de teste',
              index: 1,
              total: 3,
              status: 'Wi-Fi · SYNC_STATE',
              paused: false,
              onBack: _noop,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(PresentationStage),
      matchesGoldenFile('goldens/presentation_stage_landscape.png'),
    );
  });

  testWidgets('golden da seleção múltipla na biblioteca', (tester) async {
    await useSurface(tester, const Size(420, 900));
    await tester.pumpWidget(_libraryApp(const LibraryPage()));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Seleção múltipla'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('abertura.png'));
    await tester.pumpAndSettle();

    expect(find.text('2 selecionados'), findsOneWidget);

    await expectLater(
      find.byType(LibraryPage),
      matchesGoldenFile('goldens/library_selection.png'),
    );
  });

  testWidgets('golden do modal de renomear arquivo', (tester) async {
    await useSurface(tester, const Size(420, 900));
    await tester.pumpWidget(_libraryApp(const LibraryPage()));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(PopupMenuButton<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Renomear'));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/library_rename_dialog.png'),
    );
  });

  testWidgets('golden do modal de adicionar arquivos', (tester) async {
    await useSurface(tester, const Size(420, 900));
    await tester.pumpWidget(
      _libraryApp(
        const CreatePresentationPage(initialAssetIds: ['pdf', 'image']),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('+ Adicionar arquivos'));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/create_presentation_add_dialog.png'),
    );
  });

  testWidgets('golden das instruções de Hotspot — spec 04', (tester) async {
    await useSurface(tester, const Size(420, 900));
    await tester.pumpWidget(
      ProviderScope(child: themedApp(const DevicesPage())),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hotspot'));
    await tester.pumpAndSettle();

    expect(find.text('Conectar por Hotspot'), findsOneWidget);

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/devices_hotspot_sheet.png'),
    );
  });
}
