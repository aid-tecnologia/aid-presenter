import 'dart:convert';
import 'dart:io';

import 'package:aid_presenter/app/providers.dart';
import 'package:aid_presenter/domain/entities/media_asset.dart';
import 'package:aid_presenter/domain/entities/presentation.dart';
import 'package:aid_presenter/domain/entities/presentation_item.dart';
import 'package:aid_presenter/domain/entities/presentation_session.dart';
import 'package:aid_presenter/domain/repositories/presentation_history_repository.dart';
import 'package:aid_presenter/domain/usecases/presentation_engine.dart';
import 'package:aid_presenter/features/host/host_control_page.dart';
import 'package:aid_presenter/infrastructure/transport/wifi/wifi_host_session.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'golden_helpers.dart';

/// PNG sólido de 120×90 usado para o monitor do slide sem depender de plugins.
const _pngBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAHgAAABaCAIAAAD8YgW4AAAApUlEQVR42u3aMQ0AIAwAwTpC'
    'GpYZ2SqABRdNk17yCm7+uPlUUCAADVqgQYOmABq0QIMGTQE0aIEGDVqgQQs0aNACDVqg'
    'QYMWaNAC3RJ67aOCQIMGLdCgQSMADVqgQYOmABq0QIMGTQE0aIEGDVqgQQs0aNACDVqg'
    'e0Ibav3RoAUaNGgKoEELNGjQFECDFmjQoAUatECDBi3QoAUaNGiBBi3QoAf3AU1PU/22'
    '2lh4AAAAAElFTkSuQmCC';

class _FakeHistoryRepository implements PresentationHistoryRepository {
  @override
  Future<void> clear() async {}

  @override
  Future<void> delete(String sessionId) async {}

  @override
  Future<void> finishSession(String sessionId, {int? lastSlideIndex}) async {}

  @override
  Future<List<PresentationSession>> getAll() async => const [];

  @override
  Future<String> startSession({
    required String presentationId,
    required String presentationName,
    required int totalSlides,
    required int initialIndex,
  }) async => 'session-1';

  @override
  Future<void> updateSlide(String sessionId, int slideIndex) async {}

  @override
  Stream<List<PresentationSession>> watchAll() =>
      Stream.value(const <PresentationSession>[]);
}

void main() {
  late Directory tempDir;
  late String imagePath;
  late PresentationEngine engine;

  setUpAll(() async {
    await loadAppFont();
    tempDir = Directory.systemTemp.createTempSync('aid_golden_');
    imagePath = '${tempDir.path}/slide.png';
    File(imagePath).writeAsBytesSync(base64Decode(_pngBase64));
  });

  tearDownAll(() {
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    final now = DateTime(2026);
    final image = MediaAsset(
      id: 'image',
      name: 'abertura.png',
      type: MediaType.image,
      localPath: imagePath,
      fileSize: 222,
      checksum: 'abc',
      pageCount: 1,
      createdAt: now,
    );
    final pdf = MediaAsset(
      id: 'pdf',
      name: 'sample.pdf',
      type: MediaType.pdf,
      localPath: '${tempDir.path}/sample.pdf',
      fileSize: 100,
      checksum: 'def',
      pageCount: 3,
      createdAt: now,
    );
    engine = PresentationEngine(
      presentation: Presentation(
        id: 'p',
        name: 'Apresentação de teste',
        createdAt: now,
        updatedAt: now,
        lastSlideIndex: 1,
      ),
      items: [
        PresentationItem(
          id: 'item-image',
          presentationId: 'p',
          mediaAssetId: 'image',
          position: 0,
          pageStart: 1,
          pageEnd: 1,
        ),
        PresentationItem(
          id: 'item-pdf',
          presentationId: 'p',
          mediaAssetId: 'pdf',
          position: 1,
          pageStart: 1,
          pageEnd: 3,
        ),
      ],
      assets: {'image': image, 'pdf': pdf},
    );
  });

  Widget app() => ProviderScope(
    overrides: [
      presentationEngineProvider('p').overrideWith((ref) async => engine),
      presentationHistoryRepositoryProvider.overrideWith(
        (ref) => _FakeHistoryRepository(),
      ),
      hostSessionProvider.overrideWith((ref) {
        final session = WifiHostSession();
        ref.onDispose(() {
          session.dispose();
        });
        return session;
      }),
    ],
    child: themedApp(const HostControlPage(presentationId: 'p')),
  );

  testWidgets('golden do controle da apresentação — spec 06', (tester) async {
    await useSurface(tester, const Size(420, 900));
    await tester.pumpWidget(app());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Controle da apresentação'), findsOneWidget);

    await expectLater(
      find.byType(HostControlPage),
      matchesGoldenFile('goldens/host_control.png'),
    );
  });

  testWidgets('golden da grade de slides — spec 07', (tester) async {
    await useSurface(tester, const Size(420, 900));
    await tester.pumpWidget(app());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.text('Ver slides'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('2'), findsWidgets);

    await expectLater(
      find.byType(HostControlPage),
      matchesGoldenFile('goldens/host_slide_grid.png'),
    );
  });
}
